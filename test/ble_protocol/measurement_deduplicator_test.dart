import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/ble_protocol/measurement_deduplicator.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';

void main() {
  const dedup = MeasurementDeduplicator();
  final baseTime = DateTime.utc(2026, 12, 20, 8, 0, 0);

  Measurement mk({
    required String uuid,
    required DateTime time,
    required double weight,
    required CaptureSource source,
    int? bodyScore,
    List<String> tags = const [],
    String? note,
  }) {
    return Measurement(
      uuid: uuid,
      userId: 'u-1',
      measuredAtUtc: time,
      updatedAtUtc: time,
      sourceDeviceId: 'android',
      captureSource: source,
      evaluationSource: source == CaptureSource.bleGattOffline
          ? EvaluationSource.scaleNative
          : EvaluationSource.formulaFallback,
      weightKg: weight,
      bodyScore: bodyScore,
      tags: tags,
      note: note,
    );
  }

  test('upgrades passive reading with richer offline native evaluation', () {
    final existingPassive = mk(
      uuid: 'orig-uuid',
      time: baseTime,
      weight: 76.5,
      source: CaptureSource.blePassive,
      tags: const ['Ayunas'],
      note: 'Recién levantado',
    );
    final incomingOffline = mk(
      uuid: 'new-uuid',
      time: baseTime.add(const Duration(seconds: 45)),
      weight: 76.5,
      source: CaptureSource.bleGattOffline,
      bodyScore: 85,
    );

    final decision = dedup.evaluate(
      incoming: incomingOffline,
      existing: [existingPassive],
    );

    expect(decision.action, DedupAction.upgradeExisting);
    expect(decision.measurement?.uuid, 'orig-uuid');
    expect(decision.measurement?.captureSource, CaptureSource.bleGattOffline);
    expect(decision.measurement?.bodyScore, 85);
    expect(decision.measurement?.tags, contains('Ayunas'));
    expect(decision.measurement?.note, 'Recién levantado');
  });

  test('skips lower-priority duplicate within tolerance window', () {
    final existingOffline = mk(
      uuid: 'offline-1',
      time: baseTime,
      weight: 76.5,
      source: CaptureSource.bleGattOffline,
      bodyScore: 85,
    );
    final incomingPassive = mk(
      uuid: 'passive-1',
      time: baseTime.add(const Duration(seconds: 60)),
      weight: 76.6,
      source: CaptureSource.blePassive,
    );

    final decision = dedup.evaluate(
      incoming: incomingPassive,
      existing: [existingOffline],
    );
    expect(decision.action, DedupAction.skipDuplicate);
  });

  test('inserts new measurement when outside time/weight window', () {
    final existing = mk(
      uuid: 'm-1',
      time: baseTime,
      weight: 76.5,
      source: CaptureSource.bleGattOffline,
    );
    final later = mk(
      uuid: 'm-2',
      time: baseTime.add(const Duration(minutes: 10)),
      weight: 76.5,
      source: CaptureSource.bleGattOffline,
    );

    final decision = dedup.evaluate(incoming: later, existing: [existing]);
    expect(decision.action, DedupAction.insertNew);
  });
}
