import 'package:intl/intl.dart';

import '../models/measurement.dart';
import '../models/metric_definition.dart';

class ComparisonMetricRow {
  const ComparisonMetricRow({
    required this.definition,
    required this.valueA,
    required this.valueB,
    required this.delta,
  });

  final MetricDefinition definition;
  final double? valueA;
  final double? valueB;
  final double? delta;
}

class ComparisonReport {
  const ComparisonReport({
    required this.labelA,
    required this.labelB,
    required this.sampleCountA,
    required this.sampleCountB,
    required this.rows,
  });

  final String labelA;
  final String labelB;
  final int sampleCountA;
  final int sampleCountB;
  final List<ComparisonMetricRow> rows;
}

/// Motor puro para comparar dos fechas/pesajes concretos o dos meses completos
/// y agrupar mediciones por día para la vista Calendario mensual.
class ComparisonEngine {
  const ComparisonEngine();

  static List<MetricDefinition> get _comparableMetrics => allMetricDefinitions
      .where((d) => d.id != MetricId.bodyType)
      .toList(growable: false);

  ComparisonReport compareMeasurements(Measurement a, Measurement b) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    final rows = <ComparisonMetricRow>[];

    for (final def in _comparableMetrics) {
      final va = def.extractValue(a);
      final vb = def.extractValue(b);
      if (va == null && vb == null) continue;
      rows.add(
        ComparisonMetricRow(
          definition: def,
          valueA: va,
          valueB: vb,
          delta: (va != null && vb != null) ? vb - va : null,
        ),
      );
    }

    return ComparisonReport(
      labelA: fmt.format(a.measuredAtUtc.toLocal()),
      labelB: fmt.format(b.measuredAtUtc.toLocal()),
      sampleCountA: 1,
      sampleCountB: 1,
      rows: rows,
    );
  }

  ComparisonReport compareMonths({
    required List<Measurement> all,
    required DateTime monthA,
    required DateTime monthB,
  }) {
    final valid = all.where((m) => !m.isDeleted && !m.isOutlier).toList();
    final listA = valid.where((m) {
      final l = m.measuredAtUtc.toLocal();
      return l.year == monthA.year && l.month == monthA.month;
    }).toList();
    final listB = valid.where((m) {
      final l = m.measuredAtUtc.toLocal();
      return l.year == monthB.year && l.month == monthB.month;
    }).toList();

    double? avgOf(List<Measurement> list, MetricDefinition def) {
      final vals = list.map(def.extractValue).whereType<double>().toList();
      if (vals.isEmpty) return null;
      return vals.reduce((x, y) => x + y) / vals.length;
    }

    final rows = <ComparisonMetricRow>[];
    for (final def in _comparableMetrics) {
      final va = avgOf(listA, def);
      final vb = avgOf(listB, def);
      if (va == null && vb == null) continue;
      rows.add(
        ComparisonMetricRow(
          definition: def,
          valueA: va,
          valueB: vb,
          delta: (va != null && vb != null) ? vb - va : null,
        ),
      );
    }

    final fmt = DateFormat('MM/yyyy');
    return ComparisonReport(
      labelA: fmt.format(monthA),
      labelB: fmt.format(monthB),
      sampleCountA: listA.length,
      sampleCountB: listB.length,
      rows: rows,
    );
  }

  /// Agrupa las mediciones activas de un mes por número de día local (`1..31`).
  Map<int, List<Measurement>> groupByLocalDay({
    required List<Measurement> all,
    required int year,
    required int month,
  }) {
    final map = <int, List<Measurement>>{};
    for (final m in all) {
      if (m.isDeleted) continue;
      final local = m.measuredAtUtc.toLocal();
      if (local.year != year || local.month != month) continue;
      map.putIfAbsent(local.day, () => []).add(m);
    }
    for (final list in map.values) {
      list.sort((a, b) => b.measuredAtUtc.compareTo(a.measuredAtUtc));
    }
    return map;
  }

  /// Devuelve lista ordenada de meses distintos con datos (más reciente primero).
  List<DateTime> availableMonths(List<Measurement> all) {
    final seen = <String, DateTime>{};
    for (final m in all) {
      if (m.isDeleted) continue;
      final l = m.measuredAtUtc.toLocal();
      final key = '${l.year}-${l.month.toString().padLeft(2, '0')}';
      seen.putIfAbsent(key, () => DateTime(l.year, l.month));
    }
    final list = seen.values.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }
}
