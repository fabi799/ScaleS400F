import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/models/body_tape_measurement.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/sync/deterministic_merge_engine.dart';
import 'package:scale_s400_local/domain/sync/sync_models.dart';

void main() {
  const engine = DeterministicMergeEngine();
  final t0 = DateTime.utc(2026, 12, 20, 8, 0);

  Measurement mk({
    required String uuid,
    required DateTime updatedAt,
    required String device,
    double weight = 76.5,
    DateTime? deletedAt,
    CaptureSource source = CaptureSource.bleGattOffline,
    int? bodyScore,
  }) {
    return Measurement(
      uuid: uuid,
      userId: 'u-1',
      measuredAtUtc: t0,
      updatedAtUtc: updatedAt,
      deletedAtUtc: deletedAt,
      sourceDeviceId: device,
      captureSource: source,
      evaluationSource: EvaluationSource.scaleNative,
      weightKg: weight,
      bodyScore: bodyScore,
    );
  }

  test('propagates newer soft-delete tombstone and never resurrects', () {
    final localActive = mk(uuid: 'm-1', updatedAt: t0, device: 'android');
    final remoteDeleted = mk(
      uuid: 'm-1',
      updatedAt: t0.add(const Duration(minutes: 2)),
      device: 'windows',
      deletedAt: t0.add(const Duration(minutes: 2)),
    );

    final out = engine.merge(
      localProfiles: const [],
      localMeasurements: [localActive],
      remoteBundle: SyncBundle(
        deviceId: 'windows',
        generatedAtUtc: t0.add(const Duration(minutes: 3)),
        profiles: const [],
        measurements: [remoteDeleted],
      ),
    );

    expect(out.measurementsToUpsert.length, 1);
    expect(out.measurementsToUpsert.first.isDeleted, isTrue);
  });

  test(
    'uses deterministic sourceDeviceId tie-breaker when updatedAt is equal',
    () {
      final local = mk(
        uuid: 'm-tie',
        updatedAt: t0,
        device: 'a-device',
        weight: 76.0,
      );
      final remote = mk(
        uuid: 'm-tie',
        updatedAt: t0,
        device: 'z-device',
        weight: 76.2,
      );

      final out = engine.merge(
        localProfiles: const [],
        localMeasurements: [local],
        remoteBundle: SyncBundle(
          deviceId: 'z-device',
          generatedAtUtc: t0,
          profiles: const [],
          measurements: [remote],
        ),
      );

      expect(out.measurementsToUpsert.length, 1);
      expect(out.measurementsToUpsert.first.weightKg, 76.2);
    },
  );

  test(
    'v1.0.6: merges bodyTapeMeasurements with LWW updatedAtUtc and soft-delete',
    () {
      final localOld = BodyTapeMeasurement(
        uuid: 'bt-1',
        userId: 'u-1',
        measuredAtUtc: t0,
        updatedAtUtc: t0,
        waistCm: 85.0,
      );
      final localNewer = BodyTapeMeasurement(
        uuid: 'bt-2',
        userId: 'u-1',
        measuredAtUtc: t0,
        updatedAtUtc: t0.add(const Duration(minutes: 10)),
        waistCm: 84.0,
      );

      final remoteDeletedBt1 = localOld.copyWith(
        updatedAtUtc: t0.add(const Duration(minutes: 5)),
        deletedAtUtc: t0.add(const Duration(minutes: 5)),
      );
      final remoteStaleBt2 = localNewer.copyWith(
        updatedAtUtc: t0.add(const Duration(minutes: 2)),
        waistCm: 86.0,
      );
      final remoteNewBt3 = BodyTapeMeasurement(
        uuid: 'bt-3',
        userId: 'u-1',
        measuredAtUtc: t0.add(const Duration(days: 7)),
        updatedAtUtc: t0.add(const Duration(days: 7)),
        chestCm: 100.0,
        waistCm: 83.5,
      );

      final out = engine.merge(
        localProfiles: const [],
        localMeasurements: const [],
        localBodyTape: [localOld, localNewer],
        remoteBundle: SyncBundle(
          deviceId: 'android',
          generatedAtUtc: t0.add(const Duration(days: 7)),
          profiles: const [],
          measurements: const [],
          bodyTapeMeasurements: [
            remoteDeletedBt1,
            remoteStaleBt2,
            remoteNewBt3,
          ],
        ),
      );

      expect(out.bodyTapeToUpsert.length, 2);
      expect(
        out.bodyTapeToUpsert.where((b) => b.uuid == 'bt-1').first.isDeleted,
        isTrue,
      );
      expect(
        out.bodyTapeToUpsert.where((b) => b.uuid == 'bt-3').first.waistCm,
        83.5,
      );
      expect(out.skippedCount, 1);
    },
  );
}
