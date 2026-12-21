import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/analytics/analytics_engine.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';

void main() {
  const engine = AnalyticsEngine();

  final profile = UserProfile(
    uuid: 'u-1',
    name: 'Tester',
    sex: Sex.male,
    birthDate: DateTime.utc(1992, 1, 1),
    heightCm: 178,
    targetWeightKg: 75.0,
    targetFatPercent: 16.0,
    updatedAtUtc: DateTime.utc(2026, 12, 20),
  );

  Measurement mk(int dayOffset, double weight, {bool outlier = false}) {
    final dt = DateTime.utc(2026, 1, 1).add(Duration(days: dayOffset));
    return Measurement(
      uuid: 'm-$dayOffset-$outlier',
      userId: profile.uuid,
      measuredAtUtc: dt,
      updatedAtUtc: dt,
      sourceDeviceId: 'test',
      captureSource: CaptureSource.mock,
      evaluationSource: EvaluationSource.scaleNative,
      weightKg: weight,
      fatPercent: 18.0,
      impedance50khzOhm: 490.0,
      impedance250khzOhm: 435.0,
      isOutlier: outlier,
    );
  }

  test('excludes outliers and computes SMA 7d and overview deltas', () {
    final items = [
      mk(0, 80.0),
      mk(1, 79.8),
      mk(2, 79.6),
      mk(3, 85.0, outlier: true),
      mk(4, 79.2),
      mk(5, 79.0),
    ];

    final overview = engine.buildOverview(items, profile);
    expect(overview.latest?.weightKg, 79.0);
    expect(overview.deltaVsYesterday, closeTo(-0.2, 0.001));
    expect(
      overview.sma7d,
      closeTo((80.0 + 79.8 + 79.6 + 79.2 + 79.0) / 5, 0.01),
    );
    expect(overview.weightGoalProgress, closeTo(0.2, 0.01));
  });

  test('groups year calendar into monthly averages with min/max', () {
    final items = [
      mk(10, 80.0), // Jan
      mk(15, 78.0), // Jan
      mk(45, 77.0), // Feb
    ];

    final series = engine.buildCalendarSeries(
      all: items,
      mode: CalendarPeriodMode.year,
      anchorLocal: DateTime(2026, 6, 15),
      extractor: (m) => m.weightKg,
    );

    expect(series.length, 2);
    expect(series.first.label, 'Ene');
    expect(series.first.value, closeTo(79.0, 0.001));
    expect(series.first.minValue, 78.0);
    expect(series.first.maxValue, 80.0);
    expect(series.last.label, 'Feb');
  });

  test('downsamples large series while keeping endpoints', () {
    final points = List.generate(
      400,
      (i) => ChartPoint(
        timestamp: DateTime.utc(2026, 1, 1).add(Duration(days: i)),
        value: 80.0 - i * 0.01,
      ),
    );
    final reduced = engine.downsample(points, maxPoints: 100);
    expect(reduced.length, lessThanOrEqualTo(100));
    expect(reduced.first.value, points.first.value);
    expect(reduced.last.value, points.last.value);
  });

  test('A-10: deltaVsYesterday ignores same-day weigh-ins and returns null when yesterday is missing', () {
    final yesterday = DateTime(2026, 12, 19, 8, 0).toUtc();
    final todayAm = DateTime(2026, 12, 20, 7, 30).toUtc();
    final todayPm = DateTime(2026, 12, 20, 20, 0).toUtc();

    Measurement at(String id, DateTime dt, double w) => Measurement(
      uuid: id,
      userId: profile.uuid,
      measuredAtUtc: dt,
      updatedAtUtc: dt,
      sourceDeviceId: 'test',
      captureSource: CaptureSource.manual,
      evaluationSource: EvaluationSource.manual,
      weightKg: w,
    );

    // Dos pesajes hoy + uno ayer: deltaVsYesterday debe comparar contra ayer (78.0), no contra hoy mañana (77.2)
    final ovSameDay = engine.buildOverview(
      [
        at('y', yesterday, 78.0),
        at('t1', todayAm, 77.2),
        at('t2', todayPm, 77.5),
      ],
      profile,
      nowUtc: todayPm,
    );
    expect(ovSameDay.deltaVsYesterday, closeTo(-0.5, 0.001));

    // Sin pesaje ayer (hueco de 4 días): deltaVsYesterday debe ser null
    final ovGap = engine.buildOverview(
      [
        at('old', DateTime(2026, 12, 15, 8, 0).toUtc(), 79.0),
        at('t2', todayPm, 77.5),
      ],
      profile,
      nowUtc: todayPm,
    );
    expect(ovGap.deltaVsYesterday, isNull);
  });

  test('A-10: streakDays returns active streak for today/yesterday and 0 when broken', () {
    final d1 = DateTime(2026, 12, 18, 8, 0).toUtc();
    final d2 = DateTime(2026, 12, 19, 8, 0).toUtc();
    final d3 = DateTime(2026, 12, 20, 8, 0).toUtc();

    Measurement at(String id, DateTime dt, double w) => Measurement(
      uuid: id,
      userId: profile.uuid,
      measuredAtUtc: dt,
      updatedAtUtc: dt,
      sourceDeviceId: 'test',
      captureSource: CaptureSource.manual,
      evaluationSource: EvaluationSource.manual,
      weightKg: w,
    );

    final items = [at('1', d1, 78.0), at('2', d2, 77.8), at('3', d3, 77.5)];

    // Mismo día -> racha de 3 días
    expect(engine.buildOverview(items, profile, nowUtc: d3).streakDays, 3);
    // Al día siguiente (ayer fue último pesaje) -> racha sigue activa (3)
    expect(
      engine
          .buildOverview(
            items,
            profile,
            nowUtc: d3.add(const Duration(days: 1)),
          )
          .streakDays,
      3,
    );
    // 3 días después sin pesarse -> racha rota (0)
    expect(
      engine
          .buildOverview(
            items,
            profile,
            nowUtc: d3.add(const Duration(days: 3)),
          )
          .streakDays,
      0,
    );
  });
}
