import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../body_composition/body_composition_calculator.dart';
import '../models/measurement.dart';
import '../models/user_profile.dart';
import 's400_constants.dart';
import 's400_crypto.dart';

/// Lectura decodificada de un anuncio pasivo MiBeacon `0xFE95` (objeto `0x6E16`).
///
/// Nomenclatura ADR-004:
/// - [impedance50khzOhm]: baja frecuencia (paquete con peso).
/// - [impedance250khzOhm]: alta frecuencia (paquete final sin peso, estabilizado).
class MiBeaconS400Reading {
  const MiBeaconS400Reading({
    required this.frameCounter,
    required this.productId,
    this.profileId,
    this.weightKg,
    this.heartRateBpm,
    this.impedance50khzOhm,
    this.impedance250khzOhm,
    this.isStabilized = false,
    this.isSteppedOff = false,
    this.deviceTimestamp = 0,
  });

  final int frameCounter;
  final int productId;
  final int? profileId;
  final double? weightKg;
  final int? heartRateBpm;
  final double? impedance50khzOhm;
  final double? impedance250khzOhm;
  final bool isStabilized;
  final bool isSteppedOff;
  final int deviceTimestamp;
}

/// Decodificador Nivel 1 (Pasivo `0xFE95` / objeto `0x6E16`) en Dart puro.
class MiBeaconS400Parser {
  const MiBeaconS400Parser._();

  static final Uint8List _miBeaconAad = Uint8List.fromList([0x11]);

  /// Extrae el contador de trama (byte 4) aunque no haya clave o sea paquete idle.
  static int? extractFrameCounter(Uint8List serviceData) {
    if (serviceData.length < 5) return null;
    return serviceData[4];
  }

  /// Decodifica una trama MiBeacon v4/v5 cifrada del servicio `0xFE95`.
  static MiBeaconS400Reading? decodeAdvertisement({
    required Uint8List serviceData,
    required String mac,
    required Uint8List bleKey,
  }) {
    if (serviceData.length < 5 || bleKey.length != 16) return null;

    final frctrl = serviceData[0] | (serviceData[1] << 8);
    final version = frctrl >> 12;
    final isEncrypted = ((frctrl >> 3) & 1) == 1;
    final macIncluded = ((frctrl >> 4) & 1) == 1;
    final capabilityIncluded = ((frctrl >> 5) & 1) == 1;
    final objectIncluded = ((frctrl >> 6) & 1) == 1;

    final productId = serviceData[2] | (serviceData[3] << 8);
    final frameCounter = serviceData[4];

    if (!objectIncluded) {
      return MiBeaconS400Reading(
        frameCounter: frameCounter,
        productId: productId,
        isSteppedOff: true,
      );
    }

    if (!isEncrypted || version < 4) return null;

    var idx = 5;
    Uint8List macBytes;
    if (macIncluded) {
      if (serviceData.length < idx + 6) return null;
      macBytes = Uint8List.fromList(
        serviceData.sublist(idx, idx + 6).reversed.toList(),
      );
      idx += 6;
    } else {
      if (!isValidMac(mac)) return null;
      macBytes = hexToBytes(mac);
    }

    if (capabilityIncluded) {
      if (serviceData.length < idx + 1) return null;
      final cap = serviceData[idx];
      idx += 1;
      if ((cap & 0x20) != 0) {
        if (serviceData.length < idx + 1) return null;
        idx += 1;
      }
    }

    // Mínimo: payload(>=3) + extCounter(3) + mic(4)
    if (serviceData.length < idx + 9) return null;

    final macReversed = Uint8List.fromList(macBytes.reversed.toList());
    final extCounter = serviceData.sublist(
      serviceData.length - 7,
      serviceData.length - 4,
    );
    final nonce = concatBytes([
      macReversed,
      serviceData.sublist(2, 5),
      extCounter,
    ]);

    final ciphertext = serviceData.sublist(idx, serviceData.length - 7);
    final mic = serviceData.sublist(serviceData.length - 4);
    final plaintext = S400Crypto.aesCcmDecrypt(
      key: bleKey,
      nonce: nonce,
      ciphertextWithTag: concatBytes([ciphertext, mic]),
      aad: _miBeaconAad,
      tagLengthBytes: 4,
    );
    if (plaintext == null) return null;

    // Recorrer objetos TLV: u16 type LE, u8 len, payload
    var pos = 0;
    while (pos + 3 <= plaintext.length) {
      final objType = plaintext[pos] | (plaintext[pos + 1] << 8);
      final objLen = plaintext[pos + 2];
      final start = pos + 3;
      final end = start + objLen;
      if (end > plaintext.length) break;
      pos = end;

      if (objType != S400Constants.s400ObjectId || objLen < 9) continue;

      final view = ByteData.sublistView(plaintext, start, start + 9);
      final profileId = view.getUint8(0);
      final packed = view.getUint32(1, Endian.little);
      final deviceTs = view.getUint32(5, Endian.little);

      var mass = packed & 0x7FF;
      if (mass == 0x7FF) {
        // Centinela "sin peso" en S400 Pro
        mass = 0;
      }
      final hrRaw = (packed >> 11) & 0x7F;
      final impRaw = packed >> 18;

      if (mass == 0 && hrRaw == 0 && impRaw == 0) {
        return MiBeaconS400Reading(
          frameCounter: frameCounter,
          productId: productId,
          profileId: profileId,
          isSteppedOff: true,
          deviceTimestamp: deviceTs,
        );
      }

      final weightKg = mass > 0 ? mass / 10.0 : null;
      final hrBpm = (hrRaw > 0 && hrRaw < 127) ? hrRaw + 50 : null;

      double? imp50;
      double? imp250;
      var stabilized = false;

      if (mass == 0 && hrRaw == 0 && impRaw > 0) {
        // Último paquete: alta frecuencia 250 kHz -> estabilizado
        imp250 = impRaw / 10.0;
        stabilized = true;
      } else if (impRaw > 0) {
        // Paquete con peso: baja frecuencia 50 kHz
        imp50 = impRaw / 10.0;
      }

      return MiBeaconS400Reading(
        frameCounter: frameCounter,
        productId: productId,
        profileId: profileId,
        weightKg: weightKg,
        heartRateBpm: hrBpm,
        impedance50khzOhm: imp50,
        impedance250khzOhm: imp250,
        isStabilized: stabilized,
        deviceTimestamp: deviceTs,
      );
    }

    return null;
  }

  /// Construye un paquete MiBeacon v5 cifrado con objeto `0x6E16` (para tests).
  static Uint8List encryptAdvertisementForTest({
    required String mac,
    required Uint8List bleKey,
    required int profileId,
    required double weightKg,
    int? heartRateBpm,
    double? impedanceOhm,
    int deviceTimestamp = 1790000000,
    int productId = 0x30D9,
    int frameCounter = 1,
  }) {
    final mass = (weightKg * 10).round() & 0x7FF;
    final hrRaw = heartRateBpm != null ? (heartRateBpm - 50).clamp(1, 126) : 0;
    final impRaw = impedanceOhm != null ? (impedanceOhm * 10).round() : 0;
    final packed = mass | (hrRaw << 11) | (impRaw << 18);

    final obj = Uint8List(12);
    final bd = ByteData.sublistView(obj);
    bd.setUint16(0, S400Constants.s400ObjectId, Endian.little);
    bd.setUint8(2, 9);
    bd.setUint8(3, profileId);
    bd.setUint32(4, packed, Endian.little);
    bd.setUint32(8, deviceTimestamp, Endian.little);

    const frctrl = 0x5948; // v5, object include, encrypted, registered
    final header = Uint8List(5);
    final hbd = ByteData.sublistView(header);
    hbd.setUint16(0, frctrl, Endian.little);
    hbd.setUint16(2, productId, Endian.little);
    hbd.setUint8(4, frameCounter & 0xFF);

    final ext = Uint8List.fromList([0x00, 0x00, 0x01]);
    final macRev = Uint8List.fromList(hexToBytes(mac).reversed.toList());
    final nonce = concatBytes([macRev, header.sublist(2, 5), ext]);
    final encrypted = S400Crypto.aesCcmEncrypt(
      key: bleKey,
      nonce: nonce,
      plaintext: obj,
      aad: _miBeaconAad,
      tagLengthBytes: 4,
    );

    final ct = encrypted.sublist(0, encrypted.length - 4);
    final mic = encrypted.sublist(encrypted.length - 4);
    return concatBytes([header, ct, ext, mic]);
  }
}

/// Acumula paquetes pasivos parciales (peso + 50 kHz + FC + 250 kHz) en una
/// medición completa con fórmulas fallback locales.
class PassiveS400Accumulator {
  PassiveS400Accumulator({BodyCompositionCalculator? calculator})
    : _calculator = calculator ?? const BodyCompositionCalculator();

  final BodyCompositionCalculator _calculator;
  final _uuid = const Uuid();

  double? _weightKg;
  double? _imp50khz;
  double? _imp250khz;
  int? _heartRateBpm;
  int? _frameCounter;
  int? _deviceTimestamp;
  bool _stabilized = false;

  double? get weightKg => _weightKg;
  double? get impedance50khzOhm => _imp50khz;
  double? get impedance250khzOhm => _imp250khz;
  int? get heartRateBpm => _heartRateBpm;
  bool get isReady => _weightKg != null && (_stabilized || _imp250khz != null);

  void reset() {
    _weightKg = null;
    _imp50khz = null;
    _imp250khz = null;
    _heartRateBpm = null;
    _frameCounter = null;
    _deviceTimestamp = null;
    _stabilized = false;
  }

  void addReading(MiBeaconS400Reading reading) {
    if (reading.isSteppedOff) return;
    _frameCounter = reading.frameCounter;
    if (reading.deviceTimestamp > 0) {
      _deviceTimestamp = reading.deviceTimestamp;
    }
    if (reading.weightKg != null) _weightKg = reading.weightKg;
    if (reading.heartRateBpm != null) _heartRateBpm = reading.heartRateBpm;
    if (reading.impedance50khzOhm != null) {
      _imp50khz = reading.impedance50khzOhm;
    }
    if (reading.impedance250khzOhm != null) {
      _imp250khz = reading.impedance250khzOhm;
    }
    if (reading.isStabilized) _stabilized = true;
  }

  Measurement? buildMeasurement({
    required UserProfile profile,
    required String sourceDeviceId,
    List<String> tags = const [],
    String? note,
  }) {
    final w = _weightKg;
    if (w == null || w <= 0) return null;

    final now = DateTime.now().toUtc();
    final measuredAt =
        (_deviceTimestamp != null && _deviceTimestamp! > 1600000000)
        ? DateTime.fromMillisecondsSinceEpoch(
            _deviceTimestamp! * 1000,
            isUtc: true,
          )
        : now;

    final impForCalc = _imp50khz ?? _imp250khz;
    final comp = impForCalc != null
        ? _calculator.compute(
            weightKg: w,
            impedance50khzOhm: impForCalc,
            profile: profile,
            at: measuredAt,
          )
        : null;

    final bmi =
        comp?.bmi ??
        double.parse(
          (w / ((profile.heightCm / 100) * (profile.heightCm / 100)))
              .toStringAsFixed(1),
        );

    final ratio = (_imp50khz != null && _imp50khz! > 0 && _imp250khz != null)
        ? double.parse((_imp250khz! / _imp50khz!).toStringAsFixed(3))
        : null;

    return Measurement(
      uuid: _uuid.v4(),
      userId: profile.uuid,
      measuredAtUtc: measuredAt,
      updatedAtUtc: now,
      sourceDeviceId: sourceDeviceId,
      captureSource: CaptureSource.blePassive,
      evaluationSource: EvaluationSource.formulaFallback,
      weightKg: w,
      bmi: bmi,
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
      heartRateBpm: _heartRateBpm,
      metabolicAgeYears: comp?.metabolicAgeYears,
      bodyTypeCode: comp?.bodyTypeCode,
      bodyTypeName: comp?.bodyTypeName,
      bodyScore: comp?.bodyScore,
      impedance50khzOhm: _imp50khz,
      impedance250khzOhm: _imp250khz,
      impedanceRatio: ratio,
      tags: tags,
      note: note,
      frameCounter: _frameCounter,
      deviceTimestamp: _deviceTimestamp,
    );
  }
}
