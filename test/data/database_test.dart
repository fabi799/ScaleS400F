import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';

void main() {
  late AppDatabase db;
  late MeasurementRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = MeasurementRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'persists, soft-deletes, restores and preserves 50/250 kHz impedances',
    () async {
      final profile = await repo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 20, 8, 30);

      final m = Measurement(
        uuid: 'meas-1',
        userId: profile.uuid,
        measuredAtUtc: now,
        updatedAtUtc: now,
        sourceDeviceId: 'test-device',
        captureSource: CaptureSource.mock,
        evaluationSource: EvaluationSource.scaleNative,
        weightKg: 76.4,
        fatPercent: 17.2,
        impedance50khzOhm: 489.5,
        impedance250khzOhm: 444.7,
        heartRateBpm: 64,
        bodyScore: 84,
        tags: const ['Ayunas', 'Post-entreno'],
      );

      await repo.upsertMeasurement(m);

      var list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list.length, 1);
      expect(list.first.impedance50khzOhm, 489.5);
      expect(list.first.impedance250khzOhm, 444.7);
      expect(list.first.tags, containsAll(['Ayunas', 'Post-entreno']));

      await repo.softDeleteMeasurement('meas-1');
      list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list, isEmpty);

      await repo.restoreMeasurement('meas-1');
      list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list.length, 1);
    },
  );

  test(
    'deleteMockHistory removes only mock measurements and sync excludes mock',
    () async {
      final profile = await repo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 21, 9, 0);

      await repo.upsertMeasurement(
        Measurement(
          uuid: 'mock-1',
          userId: profile.uuid,
          measuredAtUtc: now.subtract(const Duration(days: 1)),
          updatedAtUtc: now,
          sourceDeviceId: 'mock',
          captureSource: CaptureSource.mock,
          evaluationSource: EvaluationSource.formulaFallback,
          weightKg: 75.0,
          tags: const ['Ayunas'],
        ),
      );
      await repo.upsertMeasurement(
        Measurement(
          uuid: 'real-ble-1',
          userId: profile.uuid,
          measuredAtUtc: now,
          updatedAtUtc: now,
          sourceDeviceId: 'android-ble',
          captureSource: CaptureSource.bleGattLive,
          evaluationSource: EvaluationSource.formulaFallback,
          weightKg: 76.2,
          tags: const ['Ayunas'],
        ),
      );

      final syncList = await repo.getAllMeasurementsForSync();
      expect(syncList.map((m) => m.uuid).toList(), ['real-ble-1']);

      final removed = await repo.deleteMockHistory(profile.uuid);
      expect(removed, 1);

      final remaining = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(remaining.map((m) => m.uuid).toList(), ['real-ble-1']);
    },
  );
}
