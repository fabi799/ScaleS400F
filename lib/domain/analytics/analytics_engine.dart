import 'dart:math' as math;

import '../models/measurement.dart';
import '../models/user_profile.dart';

enum RollingWindow {
  d7('7D', 7),
  d30('30D', 30),
  d90('90D', 90),
  m6('6M', 180),
  y1('1A', 365),
  all('Todo', null);

  const RollingWindow(this.label, this.days);
  final String label;
  final int? days;
}

enum CalendarPeriodMode {
  day('Día'),
  week('Semana'),
  month('Mes'),
  year('Año');

  const CalendarPeriodMode(this.label);
  final String label;
}

class ChartPoint {
  const ChartPoint({
    required this.timestamp,
    required this.value,
    this.movingAverage,
    this.minValue,
    this.maxValue,
    this.sampleCount = 1,
    this.label,
  });

  final DateTime timestamp;
  final double value;
  final double? movingAverage;
  final double? minValue;
  final double? maxValue;
  final int sampleCount;
  final String? label;
}

class PeriodSummaryStats {
  const PeriodSummaryStats({
    required this.count,
    required this.min,
    required this.max,
    required this.mean,
    required this.median,
    required this.stdDev,
    required this.netChange,
  });

  final int count;
  final double min;
  final double max;
  final double mean;
  final double median;
  final double stdDev;
  final double netChange;
}

class OverviewSummary {
  const OverviewSummary({
    required this.latest,
    required this.sma7d,
    required this.deltaVsYesterday,
    required this.deltaVsSma7d,
    required this.deltaVs30d,
    required this.streakDays,
    required this.weeklyPaceKg,
    required this.weightGoalProgress,
    required this.fatGoalProgress,
  });

  final Measurement? latest;
  final double? sma7d;
  final double? deltaVsYesterday;
  final double? deltaVsSma7d;
  final double? deltaVs30d;
  final int streakDays;
  final double? weeklyPaceKg;
  final double? weightGoalProgress;
  final double? fatGoalProgress;
}

/// Motor de analítica temporal: SMA/EMA 7d, ventanas móviles, calendario
/// navegable (Semana/Mes/Año), estadísticas de periodo y downsampling.
class AnalyticsEngine {
  const AnalyticsEngine();

  List<Measurement> filterValid(
    List<Measurement> source, {
    bool excludeOutliers = true,
  }) {
    final list = source.where((m) {
      if (m.isDeleted) return false;
      if (excludeOutliers && m.isOutlier) return false;
      return true;
    }).toList()..sort((a, b) => a.measuredAtUtc.compareTo(b.measuredAtUtc));
    return list;
  }

  /// Calcula media móvil simple de 7 días para cada medición ordenada.
  List<double> computeSma7d(
    List<Measurement> sorted,
    double? Function(Measurement) extractor,
  ) {
    final result = <double>[];
    for (var i = 0; i < sorted.length; i++) {
      final current = sorted[i];
      final cutoff = current.measuredAtUtc.subtract(const Duration(days: 7));
      var sum = 0.0;
      var count = 0;
      for (var j = i; j >= 0; j--) {
        if (sorted[j].measuredAtUtc.isBefore(cutoff)) break;
        final v = extractor(sorted[j]);
        if (v != null) {
          sum += v;
          count++;
        }
      }
      result.add(count > 0 ? sum / count : (extractor(current) ?? 0));
    }
    return result;
  }

  OverviewSummary buildOverview(
    List<Measurement> all,
    UserProfile profile, {
    DateTime? nowUtc,
  }) {
    final valid = filterValid(all, excludeOutliers: true);
    if (valid.isEmpty) {
      return const OverviewSummary(
        latest: null,
        sma7d: null,
        deltaVsYesterday: null,
        deltaVsSma7d: null,
        deltaVs30d: null,
        streakDays: 0,
        weeklyPaceKg: null,
        weightGoalProgress: null,
        fatGoalProgress: null,
      );
    }

    final latest = valid.last;
    final smaSeries = computeSma7d(valid, (m) => m.weightKg);
    final currentSma7d = smaSeries.last;

    // Comparar contra la última medición del día calendario anterior a `latest`
    final latestLocal = latest.measuredAtUtc.toLocal();
    final yesterdayDay = DateTime(
      latestLocal.year,
      latestLocal.month,
      latestLocal.day,
    ).subtract(const Duration(days: 1));
    Measurement? yesterdayMeas;
    for (var i = valid.length - 2; i >= 0; i--) {
      final l = valid[i].measuredAtUtc.toLocal();
      final day = DateTime(l.year, l.month, l.day);
      if (day == yesterdayDay) {
        yesterdayMeas = valid[i];
        break;
      }
      if (day.isBefore(yesterdayDay)) break;
    }
    final deltaYesterday = yesterdayMeas != null
        ? latest.weightKg - yesterdayMeas.weightKg
        : null;
    final deltaSma7d = latest.weightKg - currentSma7d;

    final target30d = latest.measuredAtUtc.subtract(const Duration(days: 30));
    Measurement? ref30d;
    for (final m in valid) {
      if (!m.measuredAtUtc.isAfter(target30d)) {
        ref30d = m;
      } else {
        break;
      }
    }
    ref30d ??= valid.first;
    final delta30d = ref30d.uuid != latest.uuid
        ? latest.weightKg - ref30d.weightKg
        : null;

    final referenceLocal = (nowUtc ?? DateTime.now().toUtc()).toLocal();
    final streak = _computeStreakDays(valid, nowLocal: referenceLocal);
    final pace = _computeWeeklyPaceKg(valid);

    double? weightProgress;
    if (profile.targetWeightKg != null && valid.length >= 2) {
      final start = valid.first.weightKg;
      final target = profile.targetWeightKg!;
      final totalDiff = (start - target).abs();
      if (totalDiff > 0.1) {
        final done = (start - latest.weightKg) * (start > target ? 1 : -1);
        weightProgress = (done / totalDiff).clamp(0.0, 1.0);
      }
    }

    double? fatProgress;
    if (profile.targetFatPercent != null &&
        latest.fatPercent != null &&
        valid.first.fatPercent != null) {
      final start = valid.first.fatPercent!;
      final target = profile.targetFatPercent!;
      final totalDiff = (start - target).abs();
      if (totalDiff > 0.1) {
        final done = (start - latest.fatPercent!) * (start > target ? 1 : -1);
        fatProgress = (done / totalDiff).clamp(0.0, 1.0);
      }
    }

    return OverviewSummary(
      latest: latest,
      sma7d: currentSma7d,
      deltaVsYesterday: deltaYesterday,
      deltaVsSma7d: deltaSma7d,
      deltaVs30d: delta30d,
      streakDays: streak,
      weeklyPaceKg: pace,
      weightGoalProgress: weightProgress,
      fatGoalProgress: fatProgress,
    );
  }

  List<ChartPoint> buildRollingSeries({
    required List<Measurement> all,
    required RollingWindow window,
    required double? Function(Measurement) extractor,
    bool includeSma = true,
    int maxPoints = 180,
  }) {
    final valid = filterValid(all, excludeOutliers: true);
    if (valid.isEmpty) return const [];

    final smaAll = includeSma
        ? computeSma7d(valid, extractor)
        : const <double>[];
    final anchor = valid.last.measuredAtUtc;
    final cutoff = window.days != null
        ? anchor.subtract(Duration(days: window.days!))
        : null;

    final points = <ChartPoint>[];
    for (var i = 0; i < valid.length; i++) {
      final m = valid[i];
      if (cutoff != null && m.measuredAtUtc.isBefore(cutoff)) continue;
      final v = extractor(m);
      if (v == null) continue;
      points.add(
        ChartPoint(
          timestamp: m.measuredAtUtc,
          value: v,
          movingAverage: includeSma ? smaAll[i] : null,
        ),
      );
    }

    return downsample(points, maxPoints: maxPoints);
  }

  /// Agrupación real por calendario (Día, Semana L-D, Mes, Año 12 meses).
  List<ChartPoint> buildCalendarSeries({
    required List<Measurement> all,
    required CalendarPeriodMode mode,
    required DateTime anchorLocal,
    required double? Function(Measurement) extractor,
  }) {
    final valid = filterValid(all, excludeOutliers: true);
    if (valid.isEmpty) return const [];

    if (mode == CalendarPeriodMode.day) {
      final dayStart = DateTime(
        anchorLocal.year,
        anchorLocal.month,
        anchorLocal.day,
      );
      final dayEnd = dayStart.add(const Duration(days: 1));
      return valid
          .where((m) {
            final local = m.measuredAtUtc.toLocal();
            return !local.isBefore(dayStart) && local.isBefore(dayEnd);
          })
          .map((m) {
            final v = extractor(m);
            if (v == null) return null;
            return ChartPoint(timestamp: m.measuredAtUtc, value: v);
          })
          .whereType<ChartPoint>()
          .toList();
    }

    if (mode == CalendarPeriodMode.week) {
      final monday = DateTime(
        anchorLocal.year,
        anchorLocal.month,
        anchorLocal.day - (anchorLocal.weekday - 1),
      );
      final nextMonday = monday.add(const Duration(days: 7));
      final smaAll = computeSma7d(valid, extractor);
      final points = <ChartPoint>[];
      for (var i = 0; i < valid.length; i++) {
        final local = valid[i].measuredAtUtc.toLocal();
        if (local.isBefore(monday) || !local.isBefore(nextMonday)) continue;
        final v = extractor(valid[i]);
        if (v == null) continue;
        points.add(
          ChartPoint(
            timestamp: valid[i].measuredAtUtc,
            value: v,
            movingAverage: smaAll[i],
          ),
        );
      }
      return points;
    }

    if (mode == CalendarPeriodMode.month) {
      final monthStart = DateTime(anchorLocal.year, anchorLocal.month);
      final monthEnd = DateTime(anchorLocal.year, anchorLocal.month + 1);
      final smaAll = computeSma7d(valid, extractor);
      final points = <ChartPoint>[];
      for (var i = 0; i < valid.length; i++) {
        final local = valid[i].measuredAtUtc.toLocal();
        if (local.isBefore(monthStart) || !local.isBefore(monthEnd)) continue;
        final v = extractor(valid[i]);
        if (v == null) continue;
        points.add(
          ChartPoint(
            timestamp: valid[i].measuredAtUtc,
            value: v,
            movingAverage: smaAll[i],
          ),
        );
      }
      return points;
    }

    // CalendarPeriodMode.year -> 12 buckets mensuales (media, mín, máx)
    const monthsEs = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    final buckets = List.generate(12, (_) => <double>[]);
    for (final m in valid) {
      final local = m.measuredAtUtc.toLocal();
      if (local.year != anchorLocal.year) continue;
      final v = extractor(m);
      if (v != null) {
        buckets[local.month - 1].add(v);
      }
    }

    final points = <ChartPoint>[];
    for (var monthIdx = 0; monthIdx < 12; monthIdx++) {
      final vals = buckets[monthIdx];
      if (vals.isEmpty) continue;
      final avg = vals.reduce((a, b) => a + b) / vals.length;
      final minV = vals.reduce(math.min);
      final maxV = vals.reduce(math.max);
      points.add(
        ChartPoint(
          timestamp: DateTime(anchorLocal.year, monthIdx + 1, 15).toUtc(),
          value: avg,
          minValue: minV,
          maxValue: maxV,
          sampleCount: vals.length,
          label: monthsEs[monthIdx],
        ),
      );
    }
    return points;
  }

  PeriodSummaryStats? summarize(List<ChartPoint> points) {
    if (points.isEmpty) return null;
    final values = points.map((p) => p.value).toList();
    final sorted = List<double>.from(values)..sort();
    final minV = sorted.first;
    final maxV = sorted.last;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final mid = sorted.length ~/ 2;
    final median = sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2.0;

    final variance =
        values
            .map((v) => math.pow(v - mean, 2).toDouble())
            .reduce((a, b) => a + b) /
        values.length;
    final stdDev = math.sqrt(variance);
    final netChange = values.last - values.first;

    return PeriodSummaryStats(
      count: values.length,
      min: minV,
      max: maxV,
      mean: mean,
      median: median,
      stdDev: stdDev,
      netChange: netChange,
    );
  }

  /// Reduce series largas por buckets conservando primer y último punto.
  List<ChartPoint> downsample(List<ChartPoint> points, {int maxPoints = 180}) {
    if (points.length <= maxPoints || maxPoints < 4) return points;
    final result = <ChartPoint>[points.first];
    final innerCount = maxPoints - 2;
    final bucketSize = (points.length - 2) / innerCount;

    for (var i = 0; i < innerCount; i++) {
      final start = 1 + (i * bucketSize).floor();
      final end = math.min(
        points.length - 1,
        1 + ((i + 1) * bucketSize).floor(),
      );
      if (start >= end) continue;
      final slice = points.sublist(start, end);
      final avgVal =
          slice.map((p) => p.value).reduce((a, b) => a + b) / slice.length;
      final smaSlice = slice
          .map((p) => p.movingAverage)
          .whereType<double>()
          .toList();
      final avgSma = smaSlice.isEmpty
          ? null
          : smaSlice.reduce((a, b) => a + b) / smaSlice.length;
      final midPoint = slice[slice.length ~/ 2];
      result.add(
        ChartPoint(
          timestamp: midPoint.timestamp,
          value: avgVal,
          movingAverage: avgSma,
          sampleCount: slice.length,
        ),
      );
    }

    result.add(points.last);
    return result;
  }

  int _computeStreakDays(
    List<Measurement> sorted, {
    required DateTime nowLocal,
  }) {
    final days =
        sorted
            .map((m) {
              final l = m.measuredAtUtc.toLocal();
              return DateTime(l.year, l.month, l.day);
            })
            .toSet()
            .toList()
          ..sort();
    if (days.isEmpty) return 0;

    final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
    final gapFromToday = today.difference(days.last).inDays;
    if (gapFromToday > 1) {
      // Último pesaje anterior a ayer: racha rota
      return 0;
    }

    var streak = 1;
    for (var i = days.length - 1; i > 0; i--) {
      final diff = days[i].difference(days[i - 1]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  double? _computeWeeklyPaceKg(List<Measurement> sorted) {
    if (sorted.length < 2) return null;
    final latest = sorted.last;
    final cutoff = latest.measuredAtUtc.subtract(const Duration(days: 28));
    final recent = sorted
        .where((m) => !m.measuredAtUtc.isBefore(cutoff))
        .toList();
    if (recent.length < 2) return null;

    final t0 = recent.first.measuredAtUtc.millisecondsSinceEpoch.toDouble();
    final xs = recent
        .map(
          (m) =>
              (m.measuredAtUtc.millisecondsSinceEpoch - t0) /
              Duration.millisecondsPerDay,
        )
        .toList();
    final ys = recent.map((m) => m.weightKg).toList();

    final meanX = xs.reduce((a, b) => a + b) / xs.length;
    final meanY = ys.reduce((a, b) => a + b) / ys.length;
    var num = 0.0;
    var den = 0.0;
    for (var i = 0; i < xs.length; i++) {
      final dx = xs[i] - meanX;
      num += dx * (ys[i] - meanY);
      den += dx * dx;
    }
    if (den < 0.01) return null;
    final slopePerDay = num / den;
    return slopePerDay * 7.0;
  }
}
