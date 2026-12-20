import 'dart:io';

import 'package:health/health.dart';
import 'package:uuid/uuid.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../domain/health/external_health_gateway.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';

/// Implementación Android-only de **Android Health Connect** (puente hacia
/// Huawei Health vía Health Sync). Nunca se invoca en Windows.
class HealthConnectGateway implements ExternalHealthGateway {
  HealthConnectGateway({required this.logger});

  final DiagnosticLogger logger;
  final _health = Health();
  bool _configured = false;

  static const _writeTypes = [
    HealthDataType.WEIGHT,
    HealthDataType.BODY_FAT_PERCENTAGE,
    HealthDataType.LEAN_BODY_MASS,
    HealthDataType.BODY_WATER_MASS,
    HealthDataType.HEART_RATE,
  ];

  static const _permissions = [
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ_WRITE,
  ];

  @override
  String get gatewayName => 'Android Health Connect';

  @override
  bool get isSupportedOnPlatform => Platform.isAndroid;

  Future<void> _ensureConfigured() async {
    if (!_configured && Platform.isAndroid) {
      await _health.configure();
      _configured = true;
    }
  }

  @override
  Future<bool> hasPermissions() async {
    if (!Platform.isAndroid) return false;
    await _ensureConfigured();
    try {
      final granted = await _health.hasPermissions(
        _writeTypes,
        permissions: _permissions,
      );
      return granted ?? false;
    } catch (e) {
      logger.warning('HealthConnect', 'Error comprobando permisos: $e');
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (!Platform.isAndroid) return false;
    await _ensureConfigured();
    try {
      final ok = await _health.requestAuthorization(
        _writeTypes,
        permissions: _permissions,
      );
      logger.info('HealthConnect', 'Solicitud de permisos: $ok');
      return ok;
    } catch (e) {
      logger.error('HealthConnect', 'Error solicitando permisos: $e');
      return false;
    }
  }

  @override
  Future<bool> writeMeasurement(Measurement m) async {
    if (!Platform.isAndroid) return false;
    await _ensureConfigured();
    final start = m.measuredAtUtc.toLocal();
    final end = start.add(const Duration(seconds: 1));
    var allOk = true;

    Future<void> writeOne(double? value, HealthDataType type) async {
      if (value == null) return;
      try {
        final ok = await _health.writeHealthData(
          value: value,
          type: type,
          startTime: start,
          endTime: end,
        );
        if (!ok) allOk = false;
      } catch (e) {
        allOk = false;
        logger.warning('HealthConnect', 'Error escribiendo $type: $e');
      }
    }

    await writeOne(m.weightKg, HealthDataType.WEIGHT);
    await writeOne(m.fatPercent, HealthDataType.BODY_FAT_PERCENTAGE);
    await writeOne(m.fatFreeMassKg, HealthDataType.LEAN_BODY_MASS);
    await writeOne(m.waterMassKg, HealthDataType.BODY_WATER_MASS);
    await writeOne(m.heartRateBpm?.toDouble(), HealthDataType.HEART_RATE);

    if (allOk) {
      logger.info(
        'HealthConnect',
        'Medición ${m.weightKg.toStringAsFixed(1)} kg escrita en Health Connect',
      );
    }
    return allOk;
  }

  @override
  Future<List<Measurement>> readHistoricalMeasurements({
    required UserProfile profile,
    DateTime? sinceUtc,
  }) async {
    if (!Platform.isAndroid) return const [];
    await _ensureConfigured();
    final now = DateTime.now();
    final start = (sinceUtc ?? now.subtract(const Duration(days: 365 * 3)))
        .toLocal();

    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.WEIGHT, HealthDataType.BODY_FAT_PERCENTAGE],
      startTime: start,
      endTime: now,
    );

    final byMinute = <int, Map<HealthDataType, double>>{};
    for (final p in points) {
      final numVal = p.value is NumericHealthValue
          ? (p.value as NumericHealthValue).numericValue.toDouble()
          : null;
      if (numVal == null) continue;
      final minuteKey = p.dateFrom.toUtc().millisecondsSinceEpoch ~/ 60000;
      byMinute.putIfAbsent(minuteKey, () => {})[p.type] = numVal;
    }

    const uuid = Uuid();
    final result = <Measurement>[];
    final updatedNow = DateTime.now().toUtc();

    for (final entry in byMinute.entries) {
      final weight = entry.value[HealthDataType.WEIGHT];
      if (weight == null || weight < 10 || weight > 300) continue;
      final measuredAt = DateTime.fromMillisecondsSinceEpoch(
        entry.key * 60000,
        isUtc: true,
      );
      result.add(
        Measurement(
          uuid: uuid.v4(),
          userId: profile.uuid,
          measuredAtUtc: measuredAt,
          updatedAtUtc: updatedNow,
          sourceDeviceId: 'health-connect-import',
          captureSource: CaptureSource.imported,
          evaluationSource: EvaluationSource.imported,
          weightKg: double.parse(weight.toStringAsFixed(1)),
          fatPercent: entry.value[HealthDataType.BODY_FAT_PERCENTAGE],
        ),
      );
    }

    logger.info(
      'HealthConnect',
      'Lectura puntual histórica: ${result.length} registros encontrados',
    );
    return result;
  }
}
