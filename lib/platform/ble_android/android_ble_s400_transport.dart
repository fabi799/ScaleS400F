import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/security/scale_credentials.dart';
import '../../core/security/secure_credentials_store.dart';
import '../../domain/ble_protocol/gatt_session_protocol.dart';
import '../../domain/ble_protocol/mibeacon_s400_parser.dart';
import '../../domain/ble_protocol/s400_constants.dart';
import '../../domain/body_composition/body_composition_calculator.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/scale_transport.dart';

/// Adaptador `S400GattLink` sobre `flutter_blue_plus` (exclusivamente Android).
class _FlutterBluePlusGattLink implements S400GattLink {
  _FlutterBluePlusGattLink(this._chars);

  final Map<String, BluetoothCharacteristic> _chars;
  final _controllers = <String, StreamController<Uint8List>>{};
  final _subs = <StreamSubscription<List<int>>>[];

  Future<void> subscribeAll() async {
    for (final entry in _chars.entries) {
      final uuid = entry.key;
      final char = entry.value;
      if (char.properties.notify || char.properties.indicate) {
        try {
          await char.setNotifyValue(true);
          final ctrl = _controllers.putIfAbsent(
            uuid,
            () => StreamController<Uint8List>.broadcast(),
          );
          _subs.add(
            char.onValueReceived.listen((bytes) {
              if (!ctrl.isClosed) {
                ctrl.add(Uint8List.fromList(bytes));
              }
            }),
          );
        } catch (_) {
          // Características opcionales como AVCTP/VEND1C pueden no suscribirse.
        }
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Stream<Uint8List> notificationsFor(String charUuid) {
    final normalized = charUuid.toLowerCase();
    return _controllers
        .putIfAbsent(normalized, () => StreamController<Uint8List>.broadcast())
        .stream;
  }

  @override
  Future<void> writeCharacteristic(String charUuid, Uint8List data) async {
    final char = _chars[charUuid.toLowerCase()];
    if (char == null) {
      throw S400AuthException('Característica GATT no encontrada: $charUuid');
    }
    await char.write(data.toList(), withoutResponse: true);
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    for (final c in _controllers.values) {
      await c.close();
    }
    _controllers.clear();
  }
}

/// Transporte BLE real para Xiaomi Body Composition Scale S400 (SOLO ANDROID).
///
/// Implementa la máquina de estados explícita (`idle -> checkingPermissions ->
/// scanning -> connecting -> authenticating -> liveStreaming/backfilling ->
/// disconnecting/error`), timeouts, backoff exponencial y cierre garantizado
/// de conexiones GATT en `finally`.
class AndroidBleS400Transport implements ScaleTransport {
  AndroidBleS400Transport({
    required this.credentialsStore,
    required this.logger,
    BodyCompositionCalculator? calculator,
  }) : _calculator = calculator ?? const BodyCompositionCalculator();

  final SecureCredentialsStore credentialsStore;
  final DiagnosticLogger logger;
  final BodyCompositionCalculator _calculator;

  final _stateController = StreamController<ScaleConnectionState>.broadcast();
  final _passiveAcc = PassiveS400Accumulator();
  bool _stopped = false;
  Measurement? _lastCapturedMeasurement;
  Duration _currentBackoff = S400Constants.backoffMin;

  @override
  String get transportName => 'Android BLE Xiaomi S400';

  @override
  bool get isHardwareBleAvailable => Platform.isAndroid;

  @override
  Stream<ScaleConnectionState> get connectionState => _stateController.stream;

  void _setState(ScaleConnectionState state) {
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  Future<void> _ensurePermissionsAndBluetooth() async {
    _setState(ScaleConnectionState.checkingPermissions);
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();

    final scanOk = statuses[Permission.bluetoothScan]?.isGranted ?? false;
    final connectOk = statuses[Permission.bluetoothConnect]?.isGranted ?? false;

    if (!scanOk || !connectOk) {
      // Fallback para Android <= 11 que usa localización para escaneo BLE
      final loc = await Permission.locationWhenInUse.request();
      if (!loc.isGranted) {
        throw StateError(
          'Permisos Bluetooth denegados. Concédelos en Ajustes del teléfono.',
        );
      }
    }

    final adapterState = await FlutterBluePlus.adapterState.first.timeout(
      const Duration(seconds: 4),
    );
    if (adapterState != BluetoothAdapterState.on) {
      throw StateError('Bluetooth apagado. Activa Bluetooth para continuar.');
    }
  }

  @override
  Stream<ScaleLiveReading> startLiveWeighIn({
    required UserProfile profile,
    double? referenceWeightKg,
  }) async* {
    _stopped = false;
    _lastCapturedMeasurement = null;
    _passiveAcc.reset();

    final creds = await credentialsStore.loadScaleCredentials();
    if (!creds.isReadyForSelectedMode) {
      _setState(ScaleConnectionState.error);
      throw StateError(
        'Faltan credenciales BLE de la S400 para el modo ${creds.captureMode.title}. '
        'Configúralas en Ajustes → Onboarding BLE.',
      );
    }

    try {
      await _ensurePermissionsAndBluetooth();
      logger.info(
        'BLE',
        'Iniciando captura S400 (${creds.captureMode.wire}) para ${creds.mac}',
      );

      if (creds.captureMode == BleCaptureMode.liveGatt) {
        yield* _runLiveGattSession(creds, profile);
      } else if (creds.captureMode == BleCaptureMode.passiveOnly) {
        yield* _runPassiveScanSession(creds, profile);
      } else {
        yield* _runAfterWeighInSession(creds, profile);
      }

      _currentBackoff = S400Constants.backoffMin;
    } catch (e) {
      _setState(ScaleConnectionState.error);
      logger.error('BLE', 'Error en sesión BLE S400: $e');
      _bumpBackoff();
      rethrow;
    } finally {
      await _safeStopScan();
      _setState(ScaleConnectionState.idle);
    }
  }

  /// Modo Recomendado: escucha pasiva `0xFE95` durante el pesaje y luego
  /// conecta por GATT autenticado para leer el registro nativo de 33 campos.
  Stream<ScaleLiveReading> _runAfterWeighInSession(
    ScaleCredentials creds,
    UserProfile profile,
  ) async* {
    final targetMac = normalizeMac(creds.mac);
    final bleKey = creds.hasValidBleKey ? hexToBytes(creds.bleKey) : null;
    int? lastCounter;
    DateTime? lastChangeAt;
    double lastWeight = 0.0;

    _setState(ScaleConnectionState.scanning);
    yield const ScaleLiveReading(
      weightKg: 0.0,
      isStable: false,
      progress: 0.1,
      statusMessage:
          'Súbete a la báscula (modo After-Weigh-In: sin conexión activa)...',
    );

    final controller = StreamController<ScaleLiveReading>();
    StreamSubscription<List<ScanResult>>? scanSub;

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 45));
    scanSub = FlutterBluePlus.scanResults.listen((results) {
      if (_stopped || controller.isClosed) return;
      for (final r in results) {
        if (normalizeMac(r.device.remoteId.str) != targetMac) continue;
        final serviceData = _extractFe95Data(r.advertisementData);
        if (serviceData == null) continue;

        final counter = MiBeaconS400Parser.extractFrameCounter(serviceData);
        if (counter != null && counter != lastCounter) {
          lastCounter = counter;
          lastChangeAt = DateTime.now();
        }

        if (bleKey != null) {
          final reading = MiBeaconS400Parser.decodeAdvertisement(
            serviceData: serviceData,
            mac: targetMac,
            bleKey: bleKey,
          );
          if (reading != null) {
            _passiveAcc.addReading(reading);
            if (reading.weightKg != null) {
              lastWeight = reading.weightKg!;
            }
            if (!controller.isClosed) {
              controller.add(
                ScaleLiveReading(
                  weightKg: lastWeight,
                  isStable: reading.isStabilized,
                  progress: reading.isStabilized ? 0.75 : 0.45,
                  statusMessage: reading.isStabilized
                      ? 'Pesaje detectado · Esperando evaluación nativa S400...'
                      : 'Pesaje detectado por broadcast 0xFE95...',
                ),
              );
            }
          }
        }
      }
    });

    try {
      final deadline = DateTime.now().add(const Duration(seconds: 40));
      while (!_stopped && DateTime.now().isBefore(deadline)) {
        if (lastChangeAt != null &&
            DateTime.now().difference(lastChangeAt!) >=
                S400Constants.afterWeighInDelay) {
          break;
        }
        if (lastWeight > 0) {
          yield ScaleLiveReading(
            weightKg: lastWeight,
            isStable: false,
            progress: 0.65,
            statusMessage: 'Baja de la báscula · Descargando evaluación nativa en breve...',
          );
        }
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    } finally {
      await scanSub.cancel();
      await controller.close();
      await _safeStopScan();
    }

    if (_stopped) return;

    yield ScaleLiveReading(
      weightKg: lastWeight,
      isStable: false,
      progress: 0.85,
      statusMessage: 'Conectando por GATT para descargar evaluación nativa...',
    );

    final records = await syncOfflineBackfill(profile);
    if (records.isNotEmpty) {
      records.sort((a, b) => a.measuredAtUtc.compareTo(b.measuredAtUtc));
      _lastCapturedMeasurement = records.last;
      yield ScaleLiveReading(
        weightKg: _lastCapturedMeasurement!.weightKg,
        isStable: true,
        progress: 1.0,
        statusMessage: 'Evaluación nativa S400 recibida correctamente',
      );
    } else if (_passiveAcc.weightKg != null) {
      _lastCapturedMeasurement = _passiveAcc.buildMeasurement(
        profile: profile,
        sourceDeviceId: 'android-ble',
      );
      yield ScaleLiveReading(
        weightKg: _lastCapturedMeasurement!.weightKg,
        isStable: true,
        progress: 1.0,
        statusMessage: 'Capturado desde broadcast pasivo 0xFE95',
      );
    } else {
      throw StateError(
        'No se encontraron registros nuevos en la báscula. '
        'Asegúrate de haber cerrado/eliminado la S400 de Xiaomi Home.',
      );
    }
  }

  /// Modo Pasivo `0xFE95` (Nivel 1 sin GATT).
  Stream<ScaleLiveReading> _runPassiveScanSession(
    ScaleCredentials creds,
    UserProfile profile,
  ) async* {
    final targetMac = normalizeMac(creds.mac);
    final bleKey = hexToBytes(creds.bleKey);

    _setState(ScaleConnectionState.scanning);
    yield const ScaleLiveReading(
      weightKg: 0.0,
      isStable: false,
      progress: 0.15,
      statusMessage: 'Escuchando anuncios cifrados MiBeacon 0xFE95...',
    );

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 40));
    final sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        if (normalizeMac(r.device.remoteId.str) != targetMac) continue;
        final data = _extractFe95Data(r.advertisementData);
        if (data == null) continue;
        final reading = MiBeaconS400Parser.decodeAdvertisement(
          serviceData: data,
          mac: targetMac,
          bleKey: bleKey,
        );
        if (reading != null) {
          _passiveAcc.addReading(reading);
        }
      }
    });

    try {
      final deadline = DateTime.now().add(const Duration(seconds: 38));
      while (!_stopped && DateTime.now().isBefore(deadline)) {
        if (_passiveAcc.isReady) {
          _lastCapturedMeasurement = _passiveAcc.buildMeasurement(
            profile: profile,
            sourceDeviceId: 'android-ble',
          );
          yield ScaleLiveReading(
            weightKg: _lastCapturedMeasurement!.weightKg,
            isStable: true,
            progress: 1.0,
            statusMessage: 'Pesaje pasivo estabilizado (50/250 kHz)',
          );
          return;
        }
        if (_passiveAcc.weightKg != null) {
          yield ScaleLiveReading(
            weightKg: _passiveAcc.weightKg!,
            isStable: false,
            progress: 0.6,
            statusMessage: 'Peso detectado · Esperando impedancia 250 kHz...',
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (_passiveAcc.weightKg != null) {
        _lastCapturedMeasurement = _passiveAcc.buildMeasurement(
          profile: profile,
          sourceDeviceId: 'android-ble',
        );
        yield ScaleLiveReading(
          weightKg: _lastCapturedMeasurement!.weightKg,
          isStable: true,
          progress: 1.0,
          statusMessage: 'Pesaje pasivo capturado',
        );
      } else {
        throw StateError('Tiempo agotado sin recibir anuncios de la S400.');
      }
    } finally {
      await sub.cancel();
      await _safeStopScan();
    }
  }

  /// Modo Live GATT Continuo (~0.3 s) + cálculo fallback local.
  Stream<ScaleLiveReading> _runLiveGattSession(
    ScaleCredentials creds,
    UserProfile profile,
  ) async* {
    BluetoothDevice? device;
    _FlutterBluePlusGattLink? link;
    S400GattSession? session;

    try {
      _setState(ScaleConnectionState.scanning);
      yield const ScaleLiveReading(
        weightKg: 0.0,
        isStable: false,
        progress: 0.1,
        statusMessage: 'Buscando báscula Xiaomi S400...',
      );

      device = await _findScaleDevice(creds.mac);
      _setState(ScaleConnectionState.connecting);
      yield const ScaleLiveReading(
        weightKg: 0.0,
        isStable: false,
        progress: 0.25,
        statusMessage: 'Conectando por BLE GATT...',
      );

      await device.connect(
        license: License.nonprofit,
        timeout: S400Constants.connectTimeout,
      );
      link = await _discoverAndSubscribe(device);

      _setState(ScaleConnectionState.authenticating);
      yield const ScaleLiveReading(
        weightKg: 0.0,
        isStable: false,
        progress: 0.4,
        statusMessage: 'Autenticando Mi Home v2...',
      );

      session = S400GattSession(
        link: link,
        loginToken: hexToBytes(creds.loginToken),
      );
      await session.login();

      _setState(ScaleConnectionState.liveStreaming);
      yield const ScaleLiveReading(
        weightKg: 0.0,
        isStable: false,
        progress: 0.5,
        statusMessage: 'Conectado · Súbete a la báscula...',
      );

      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (!_stopped && DateTime.now().isBefore(deadline)) {
        final ev = await session.nextEvent(const Duration(seconds: 3));
        if (ev == null) continue;

        if (ev.type == S400CmtpEventType.live && ev.weightKg != null) {
          yield ScaleLiveReading(
            weightKg: ev.weightKg!,
            isStable: ev.isStable,
            progress: ev.isStable ? 0.85 : 0.65,
            statusMessage: ev.isStable
                ? 'Peso estabilizado · Leyendo impedancias...'
                : 'Midiendo peso en vivo...',
          );
        } else if (ev.type == S400CmtpEventType.finalFrame &&
            ev.weightKg != null) {
          final now = DateTime.now().toUtc();
          final imp = ev.impedance50khzOhm ?? ev.impedance250khzOhm;
          final comp = imp != null
              ? _calculator.compute(
                  weightKg: ev.weightKg!,
                  impedance50khzOhm: imp,
                  profile: profile,
                  at: now,
                )
              : null;

          final ratio =
              (ev.impedance50khzOhm != null &&
                  ev.impedance50khzOhm! > 0 &&
                  ev.impedance250khzOhm != null)
              ? double.parse(
                  (ev.impedance250khzOhm! / ev.impedance50khzOhm!)
                      .toStringAsFixed(3),
                )
              : null;

          _lastCapturedMeasurement = Measurement(
            uuid: const Uuid().v4(),
            userId: profile.uuid,
            measuredAtUtc: now,
            updatedAtUtc: now,
            sourceDeviceId: 'android-ble',
            captureSource: CaptureSource.bleGattLive,
            evaluationSource: EvaluationSource.formulaFallback,
            weightKg: ev.weightKg!,
            bmi: comp?.bmi,
            fatPercent: comp?.fatPercent,
            fatMassKg: comp?.fatMassKg,
            muscleMassKg: comp?.muscleMassKg,
            musclePercent: comp?.musclePercent,
            fatFreeMassKg: comp?.fatFreeMassKg,
            waterPercent: comp?.waterPercent,
            waterMassKg: comp?.waterMassKg,
            boneMassKg: comp?.boneMassKg,
            bonePercent: comp?.bonePercent,
            visceralFat: comp?.visceralFat,
            proteinPercent: comp?.proteinPercent,
            proteinMassKg: comp?.proteinMassKg,
            bmrKcalDay: comp?.bmrKcalDay,
            idealWeightKg: comp?.idealWeightKg,
            metabolicAgeYears: comp?.metabolicAgeYears,
            bodyTypeCode: comp?.bodyTypeCode,
            bodyTypeName: comp?.bodyTypeName,
            bodyScore: comp?.bodyScore,
            impedance50khzOhm: ev.impedance50khzOhm,
            impedance250khzOhm: ev.impedance250khzOhm,
            impedanceRatio: ratio,
            deviceTimestamp: ev.deviceTimestamp,
            rawPayload: ev.fields.join(','),
          );

          yield ScaleLiveReading(
            weightKg: ev.weightKg!,
            isStable: true,
            progress: 1.0,
            statusMessage: 'Medición Live GATT completada',
          );
          return;
        }
      }
      throw StateError(
        'No se recibió trama final de la S400 antes del timeout.',
      );
    } finally {
      _setState(ScaleConnectionState.disconnecting);
      await session?.dispose();
      await link?.dispose();
      if (device != null) {
        try {
          await device.disconnect();
        } catch (_) {}
      }
    }
  }

  /// Descarga directa de registros almacenados en memoria interna de la S400
  /// (`siid=9, aiid=1`, sin enviar `end-of-reception`).
  Future<List<Measurement>> syncOfflineBackfill(UserProfile profile) async {
    final creds = await credentialsStore.loadScaleCredentials();
    if (!creds.hasValidMac || !creds.hasValidLoginToken) {
      throw StateError(
        'Configura MAC y login_token (24 hex) en Onboarding BLE para leer la memoria interna.',
      );
    }

    await _ensurePermissionsAndBluetooth();
    BluetoothDevice? device;
    _FlutterBluePlusGattLink? link;
    S400GattSession? session;

    try {
      _setState(ScaleConnectionState.scanning);
      device = await _findScaleDevice(creds.mac);

      _setState(ScaleConnectionState.connecting);
      await device.connect(
        license: License.nonprofit,
        timeout: S400Constants.connectTimeout,
      );
      link = await _discoverAndSubscribe(device);

      _setState(ScaleConnectionState.authenticating);
      session = S400GattSession(
        link: link,
        loginToken: hexToBytes(creds.loginToken),
      );
      await session.login();

      _setState(ScaleConnectionState.backfilling);
      final stored = await session.requestOfflineData();
      logger.info(
        'BLE',
        'Backfill completado: ${stored.length} registros leídos desde memoria S400',
      );
      _currentBackoff = S400Constants.backoffMin;

      return stored
          .map(
            (r) => r.toMeasurement(
              profile: profile,
              fallbackCalculator: _calculator,
              sourceDeviceId: 'android-ble',
            ),
          )
          .toList();
    } finally {
      _setState(ScaleConnectionState.disconnecting);
      await session?.dispose();
      await link?.dispose();
      if (device != null) {
        try {
          await device.disconnect();
        } catch (_) {}
      }
      _setState(ScaleConnectionState.idle);
    }
  }

  @override
  Future<Measurement> finalizeWeighIn({
    required UserProfile profile,
    required double finalWeightKg,
    List<String> tags = const [],
    String? note,
  }) async {
    final captured = _lastCapturedMeasurement;
    if (captured != null) {
      return captured.copyWith(
        tags: tags,
        note: note,
        updatedAtUtc: DateTime.now().toUtc(),
      );
    }
    final now = DateTime.now().toUtc();
    return Measurement(
      uuid: const Uuid().v4(),
      userId: profile.uuid,
      measuredAtUtc: now,
      updatedAtUtc: now,
      sourceDeviceId: 'android-ble',
      captureSource: CaptureSource.blePassive,
      evaluationSource: EvaluationSource.manual,
      weightKg: finalWeightKg,
      tags: tags,
      note: note,
    );
  }

  Future<BluetoothDevice> _findScaleDevice(String mac) async {
    final targetMac = normalizeMac(mac);
    final completer = Completer<BluetoothDevice>();
    final sub = FlutterBluePlus.scanResults.listen((results) {
      if (completer.isCompleted) return;
      for (final r in results) {
        if (normalizeMac(r.device.remoteId.str) == targetMac) {
          completer.complete(r.device);
          return;
        }
      }
    });

    try {
      await FlutterBluePlus.startScan(timeout: S400Constants.connectTimeout);
      return await completer.future.timeout(
        S400Constants.connectTimeout,
        onTimeout: () => throw StateError(
          'No se encontró la S400. Súbete brevemente para despertarla y reintenta.',
        ),
      );
    } finally {
      await sub.cancel();
      await _safeStopScan();
    }
  }

  Future<_FlutterBluePlusGattLink> _discoverAndSubscribe(
    BluetoothDevice device,
  ) async {
    final services = await device.discoverServices();
    final charMap = <String, BluetoothCharacteristic>{};
    for (final svc in services) {
      for (final c in svc.characteristics) {
        charMap[c.uuid.str128.toLowerCase()] = c;
      }
    }
    final link = _FlutterBluePlusGattLink(charMap);
    await link.subscribeAll();
    return link;
  }

  Uint8List? _extractFe95Data(AdvertisementData adv) {
    for (final entry in adv.serviceData.entries) {
      final key = entry.key.str128.toLowerCase();
      if (key == S400Constants.miBeaconServiceUuid ||
          entry.key.str.toLowerCase() == 'fe95') {
        return Uint8List.fromList(entry.value);
      }
    }
    return null;
  }

  void _bumpBackoff() {
    final nextSec = _currentBackoff.inSeconds * 2;
    _currentBackoff = Duration(
      seconds: nextSec.clamp(
        S400Constants.backoffMin.inSeconds,
        S400Constants.backoffMax.inSeconds,
      ),
    );
  }

  Future<void> _safeStopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    await _safeStopScan();
    _setState(ScaleConnectionState.idle);
  }

  @override
  Future<void> dispose() async {
    _stopped = true;
    await _safeStopScan();
    await _stateController.close();
  }
}
