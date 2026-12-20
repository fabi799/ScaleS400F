import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/analytics/comparison_engine.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/metric_definition.dart';

Measurement _sample({
  required String uuid,
  required DateTime measuredAtUtc,
  required double weightKg,
  double? fatPercent,
  double? muscleMassKg,
  double? impedance50khzOhm,
  double? impedance250khzOhm,
  bool isOutlier = false,
  DateTime? deletedAtUtc,
}) {
  return Measurement(
    uuid: uuid,
    userId: 'u1',
    measuredAtUtc: measuredAtUtc,
    updatedAtUtc: measuredAtUtc,
    deletedAtUtc: deletedAtUtc,
    sourceDeviceId: 'mock',
    captureSource: CaptureSource.mock,
    evaluationSource: EvaluationSource.formulaFallback,
    weightKg: weightKg,
    fatPercent: fatPercent,
    muscleMassKg: muscleMassKg,
    impedance50khzOhm: impedance50khzOhm,
    impedance250khzOhm: impedance250khzOhm,
    isOutlier: isOutlier,
  );
}

void main() {
  const engine = ComparisonEngine();

  group('ComparisonEngine', () {
    test('compareMeasurements computes exact deltas across metrics', () {
      final a = _sample(
        uuid: 'a',
        measuredAtUtc: DateTime.utc(2026, 1, 10, 8, 0),
        weightKg: 78.5,
        fatPercent: 21.0,
        muscleMassKg: 58.0,
        impedance50khzOhm: 520.0,
        impedance250khzOhm: 430.0,
      );
      final b = _sample(
        uuid: 'b',
        measuredAtUtc: DateTime.utc(2026, 2, 10, 8, 0),
        weightKg: 76.0,
        fatPercent: 19.5,
        muscleMassKg: 58.8,
        impedance50khzOhm: 510.0,
        impedance250khzOhm: 425.0,
      );

      final report = engine.compareMeasurements(a, b);
      expect(report.sampleCountA, 1);
      expect(report.sampleCountB, 1);

      final weightRow = report.rows.firstWhere(
        (r) => r.definition.id == MetricId.weightKg,
      );
      expect(weightRow.valueA, closeTo(78.5, 0.001));
      expect(weightRow.valueB, closeTo(76.0, 0.001));
      expect(weightRow.delta, closeTo(-2.5, 0.001));

      final fatRow = report.rows.firstWhere(
        (r) => r.definition.id == MetricId.fatPercent,
      );
      expect(fatRow.delta, closeTo(-1.5, 0.001));

      final muscleRow = report.rows.firstWhere(
        (r) => r.definition.id == MetricId.muscleMassKg,
      );
      expect(muscleRow.delta, closeTo(0.8, 0.001));
    });

    test(
      'compareMonths averages valid samples and excludes outliers/deleted',
      () {
        final all = [
          _sample(
            uuid: 'jan1',
            measuredAtUtc: DateTime(2026, 1, 5, 9, 0).toUtc(),
            weightKg: 80.0,
            fatPercent: 22.0,
          ),
          _sample(
            uuid: 'jan2',
            measuredAtUtc: DateTime(2026, 1, 20, 9, 0).toUtc(),
            weightKg: 78.0,
            fatPercent: 20.0,
          ),
          // Outlier in Jan should be ignored in month average.
          _sample(
            uuid: 'jan-outlier',
            measuredAtUtc: DateTime(2026, 1, 22, 9, 0).toUtc(),
            weightKg: 95.0,
            fatPercent: 35.0,
            isOutlier: true,
          ),
          // Deleted in Feb should be ignored.
          _sample(
            uuid: 'feb-deleted',
            measuredAtUtc: DateTime(2026, 2, 2, 9, 0).toUtc(),
            weightKg: 60.0,
            deletedAtUtc: DateTime.utc(2026, 2, 3),
          ),
          _sample(
            uuid: 'feb1',
            measuredAtUtc: DateTime(2026, 2, 10, 9, 0).toUtc(),
            weightKg: 76.0,
            fatPercent: 19.0,
          ),
          _sample(
            uuid: 'feb2',
            measuredAtUtc: DateTime(2026, 2, 24, 9, 0).toUtc(),
            weightKg: 74.0,
            fatPercent: 18.0,
          ),
        ];

        final report = engine.compareMonths(
          all: all,
          monthA: DateTime(2026, 1),
          monthB: DateTime(2026, 2),
        );

        expect(report.sampleCountA, 2);
        expect(report.sampleCountB, 2);

        final weightRow = report.rows.firstWhere(
          (r) => r.definition.id == MetricId.weightKg,
        );
        expect(weightRow.valueA, closeTo(79.0, 0.001));
        expect(weightRow.valueB, closeTo(75.0, 0.001));
        expect(weightRow.delta, closeTo(-4.0, 0.001));

        final fatRow = report.rows.firstWhere(
          (r) => r.definition.id == MetricId.fatPercent,
        );
        expect(fatRow.valueA, closeTo(21.0, 0.001));
        expect(fatRow.valueB, closeTo(18.5, 0.001));
        expect(fatRow.delta, closeTo(-2.5, 0.001));
      },
    );

    test(
      'groupByLocalDay groups active entries by day sorted newest first',
      () {
        final all = [
          _sample(
            uuid: 'd1-am',
            measuredAtUtc: DateTime(2026, 3, 15, 7, 30).toUtc(),
            weightKg: 75.2,
          ),
          _sample(
            uuid: 'd1-pm',
            measuredAtUtc: DateTime(2026, 3, 15, 20, 0).toUtc(),
            weightKg: 75.8,
          ),
          _sample(
            uuid: 'd1-del',
            measuredAtUtc: DateTime(2026, 3, 15, 12, 0).toUtc(),
            weightKg: 70.0,
            deletedAtUtc: DateTime.utc(2026, 3, 16),
          ),
          _sample(
            uuid: 'other-month',
            measuredAtUtc: DateTime(2026, 4, 15, 8, 0).toUtc(),
            weightKg: 74.5,
          ),
        ];

        final grouped = engine.groupByLocalDay(all: all, year: 2026, month: 3);
        expect(grouped.keys, [15]);
        expect(grouped[15]!.map((m) => m.uuid).toList(), ['d1-pm', 'd1-am']);

        final months = engine.availableMonths(all);
        expect(months, [DateTime(2026, 4), DateTime(2026, 3)]);
      },
    );
  });
}
