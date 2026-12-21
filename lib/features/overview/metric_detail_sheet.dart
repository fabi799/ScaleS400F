import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/body_composition/healthy_ranges.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/metric_definition.dart';
import '../../domain/models/user_profile.dart';
import '../shared/providers.dart';

class MetricDetailSheet extends ConsumerStatefulWidget {
  const MetricDetailSheet({
    super.key,
    required this.definition,
    required this.profile,
    required this.measurements,
  });

  final MetricDefinition definition;
  final UserProfile profile;
  final List<Measurement> measurements;

  @override
  ConsumerState<MetricDetailSheet> createState() => _MetricDetailSheetState();
}

class _MetricDetailSheetState extends ConsumerState<MetricDetailSheet> {
  CalendarPeriodMode _mode = CalendarPeriodMode.month;
  late DateTime _anchor;

  Measurement? get _latestNonOutlier {
    for (final m in widget.measurements) {
      if (!m.isDeleted && !m.isOutlier) return m;
    }
    return widget.measurements.isNotEmpty ? widget.measurements.first : null;
  }

  @override
  void initState() {
    super.initState();
    final latest = _latestNonOutlier;
    _anchor = latest != null ? latest.measuredAtUtc.toLocal() : DateTime.now();
  }

  void _shiftAnchor(int step) {
    setState(() {
      _anchor = switch (_mode) {
        CalendarPeriodMode.day => _anchor.add(Duration(days: step)),
        CalendarPeriodMode.week => _anchor.add(Duration(days: 7 * step)),
        CalendarPeriodMode.month => DateTime(
          _anchor.year,
          _anchor.month + step,
          15,
        ),
        CalendarPeriodMode.year => DateTime(_anchor.year + step, 6, 15),
      };
    });
  }

  String _periodLabel() {
    return switch (_mode) {
      CalendarPeriodMode.day => DateFormat('dd/MM/yyyy').format(_anchor),
      CalendarPeriodMode.week => () {
        final mon = DateTime(
          _anchor.year,
          _anchor.month,
          _anchor.day - (_anchor.weekday - 1),
        );
        final sun = mon.add(const Duration(days: 6));
        return '${DateFormat('dd/MM').format(mon)} – ${DateFormat('dd/MM/yyyy').format(sun)}';
      }(),
      CalendarPeriodMode.month => DateFormat('MM/yyyy').format(_anchor),
      CalendarPeriodMode.year => '${_anchor.year}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(analyticsEngineProvider);
    final rangeEval = ref.watch(healthyRangeEvaluatorProvider);
    final latest = _latestNonOutlier;
    final latestValue = latest != null
        ? widget.definition.extractValue(latest)
        : null;
    final eval = rangeEval.evaluate(
      metricId: widget.definition.id,
      value: latestValue,
      profile: widget.profile,
    );

    final series = engine.buildCalendarSeries(
      all: widget.measurements,
      mode: _mode,
      anchorLocal: _anchor,
      extractor: widget.definition.extractValue,
    );
    final stats = engine.summarize(series);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.definition.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.definition.category.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (latest != null)
                    Text(
                      widget.definition.formatValue(latest),
                      style: AppTextStyles.numeric(
                        theme.textTheme.headlineSmall,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.definition.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
              if (eval != null && latestValue != null) ...[
                const SizedBox(height: 16),
                _HealthyRangeBar(
                  evaluation: eval,
                  value: latestValue,
                  decimals: widget.definition.decimals,
                  unit: widget.definition.unit,
                ),
              ],
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<CalendarPeriodMode>(
                    segments: CalendarPeriodMode.values
                        .map(
                          (m) => ButtonSegment(value: m, label: Text(m.label)),
                        )
                        .toList(),
                    selected: {_mode},
                    onSelectionChanged: (sel) {
                      setState(() => _mode = sel.first);
                    },
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Anterior',
                        onPressed: () => _shiftAnchor(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        _periodLabel(),
                        style: AppTextStyles.numeric(
                          theme.textTheme.labelLarge,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Siguiente',
                        onPressed: () => _shiftAnchor(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: series.isEmpty
                    ? Center(
                        child: Text(
                          'Sin registros en este periodo.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : _MetricMiniChart(
                        points: series,
                        decimals: widget.definition.decimals,
                        unit: widget.definition.unit,
                      ),
              ),
              if (stats != null) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _StatPill(
                      label: 'Mín',
                      value: stats.min.toStringAsFixed(
                        widget.definition.decimals,
                      ),
                    ),
                    _StatPill(
                      label: 'Media',
                      value: stats.mean.toStringAsFixed(
                        widget.definition.decimals,
                      ),
                    ),
                    _StatPill(
                      label: 'Máx',
                      value: stats.max.toStringAsFixed(
                        widget.definition.decimals,
                      ),
                    ),
                    _StatPill(
                      label: 'Cambio',
                      value:
                          '${stats.netChange >= 0 ? '+' : ''}${stats.netChange.toStringAsFixed(widget.definition.decimals)}',
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthyRangeBar extends StatelessWidget {
  const _HealthyRangeBar({
    required this.evaluation,
    required this.value,
    required this.decimals,
    required this.unit,
  });

  final HealthyRangeEvaluation evaluation;
  final double value;
  final int decimals;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final span = math.max(0.001, evaluation.maxScale - evaluation.minScale);
    final hasHighSegment = evaluation.optimalMax < evaluation.maxScale;
    final lowFlex = (((evaluation.lowMax - evaluation.minScale) / span) * 100)
        .round()
        .clamp(1, 98);
    final optFlex = (((evaluation.optimalMax - evaluation.lowMax) / span) * 100)
        .round()
        .clamp(1, hasHighSegment ? 98 : 99);
    final highFlex = hasHighSegment ? math.max(1, 100 - lowFlex - optFlex) : 0;
    final normPos = ((value - evaluation.minScale) / span).clamp(0.0, 1.0);

    final zoneColor = switch (evaluation.zone) {
      RangeZone.low => AppColors.secondary,
      RangeZone.optimal => AppColors.optimal,
      RangeZone.high => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: zoneColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  evaluation.zone.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: zoneColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Óptimo: ${evaluation.lowMax.toStringAsFixed(decimals)} – ${evaluation.optimalMax.toStringAsFixed(decimals)} $unit',
                  style: AppTextStyles.numeric(theme.textTheme.bodySmall),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final markerX = (constraints.maxWidth * normPos).clamp(
                6.0,
                constraints.maxWidth - 6.0,
              );
              return SizedBox(
                height: 22,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: lowFlex,
                            child: Container(
                              height: 8,
                              color: AppColors.secondary.withValues(
                                alpha: 0.65,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: optFlex,
                            child: Container(
                              height: 8,
                              color: AppColors.optimal.withValues(alpha: 0.8),
                            ),
                          ),
                          if (highFlex > 0)
                            Expanded(
                              flex: highFlex,
                              child: Container(
                                height: 8,
                                color: AppColors.warning.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: markerX - 6,
                      child: Container(
                        width: 12,
                        height: 18,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: theme.colorScheme.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            evaluation.guidance,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricMiniChart extends StatelessWidget {
  const _MetricMiniChart({
    required this.points,
    required this.decimals,
    required this.unit,
  });

  final List<ChartPoint> points;
  final int decimals;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spots = <FlSpot>[
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].value),
    ];
    final values = points.map((p) => p.value).toList();
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final pad = math.max(0.5, (maxV - minV) * 0.15);

    return LineChart(
      LineChartData(
        minY: minV - pad,
        maxY: maxV + pad,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outline.withValues(alpha: 0.4),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(decimals),
                style: AppTextStyles.numeric(theme.textTheme.labelSmall),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: math.max(1, (points.length / 4).floorToDouble()),
              getTitlesWidget: (v, _) {
                final idx = v.round();
                if (idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                final p = points[idx];
                final text =
                    p.label ??
                    DateFormat('dd/MM').format(p.timestamp.toLocal());
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(text, style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
              final idx = s.x.round().clamp(0, points.length - 1);
              final pt = points[idx];
              final dateLabel =
                  pt.label ??
                  DateFormat('dd/MM/yyyy').format(pt.timestamp.toLocal());
              return LineTooltipItem(
                '${s.y.toStringAsFixed(decimals)} $unit\n$dateLabel',
                AppTextStyles.numeric(
                  theme.textTheme.labelMedium,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: theme.colorScheme.primary,
            barWidth: 2.5,
            dotData: FlDotData(show: points.length <= 20),
            belowBarData: BarAreaData(
              show: true,
              color: theme.colorScheme.primary.withValues(alpha: 0.14),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.numeric(
              theme.textTheme.titleSmall,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
