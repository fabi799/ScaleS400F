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
}
