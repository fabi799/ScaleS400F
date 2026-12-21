import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/models/measurement.dart';
import '../shared/providers.dart';

enum ChartViewMode {
  weight('Peso + SMA 7d'),
  composition('Composición'),
  rawSensors('Sensores 50/250 kHz');

  const ChartViewMode(this.label);
  final String label;
}

enum TimeFilterKind {
  rolling('Ventana móvil'),
  calendar('Calendario');

  const TimeFilterKind(this.label);
  final String label;
}

class ChartsScreen extends ConsumerStatefulWidget {
  const ChartsScreen({super.key});

  @override
  ConsumerState<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends ConsumerState<ChartsScreen> {
  ChartViewMode _chartMode = ChartViewMode.weight;
  TimeFilterKind _timeKind = TimeFilterKind.rolling;
  RollingWindow _rollingWindow = RollingWindow.d90;
  CalendarPeriodMode _calendarMode = CalendarPeriodMode.month;
  DateTime _anchor = DateTime.now();
  bool _compositionMuscleVsFat = false;

  void _shiftCalendar(int delta) {
    setState(() {
      _anchor = switch (_calendarMode) {
        CalendarPeriodMode.day => _anchor.add(Duration(days: delta)),
        CalendarPeriodMode.week => _anchor.add(Duration(days: 7 * delta)),
        CalendarPeriodMode.month => DateTime(
          _anchor.year,
          _anchor.month + delta,
          15,
        ),
        CalendarPeriodMode.year => DateTime(_anchor.year + delta, 6, 15),
      };
    });
  }

  String _calendarLabel() {
    return switch (_calendarMode) {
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

  List<ChartPoint> _buildSeries(
    AnalyticsEngine engine,
    List<Measurement> all,
    double? Function(Measurement) extractor, {
    bool includeSma = false,
  }) {
    if (_timeKind == TimeFilterKind.rolling) {
      return engine.buildRollingSeries(
        all: all,
        window: _rollingWindow,
        extractor: extractor,
        includeSma: includeSma,
      );
    }
    return engine.buildCalendarSeries(
      all: all,
      mode: _calendarMode,
      anchorLocal: _anchor,
      extractor: extractor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final measurements =
        ref.watch(measurementsStreamProvider).value ?? const [];
    final profile = ref.watch(activeProfileProvider).value;
    final engine = ref.watch(analyticsEngineProvider);
    final theme = Theme.of(context);

    final primarySeries = switch (_chartMode) {
      ChartViewMode.weight => _buildSeries(
        engine,
        measurements,
        (m) => m.weightKg,
        includeSma: true,
      ),
      ChartViewMode.composition => _buildSeries(
        engine,
        measurements,
        (m) => _compositionMuscleVsFat ? m.muscleMassKg : m.weightKg,
      ),
      ChartViewMode.rawSensors => _buildSeries(
        engine,
        measurements,
        (m) => m.impedance50khzOhm,
      ),
    };

    final secondarySeries = switch (_chartMode) {
      ChartViewMode.weight => const <ChartPoint>[],
      ChartViewMode.composition => _buildSeries(
        engine,
        measurements,
        (m) => _compositionMuscleVsFat ? m.fatMassKg : m.fatPercent,
      ),
      ChartViewMode.rawSensors => _buildSeries(
        engine,
        measurements,
        (m) => m.impedance250khzOhm,
      ),
    };

    final stats = engine.summarize(primarySeries);
    final latest = measurements.isNotEmpty ? measurements.first : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 980;
        final chartCard = Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<ChartViewMode>(
                      segments: ChartViewMode.values
                          .map(
                            (m) =>
                                ButtonSegment(value: m, label: Text(m.label)),
                          )
                          .toList(),
                      selected: {_chartMode},
                      onSelectionChanged: (sel) =>
                          setState(() => _chartMode = sel.first),
                    ),
                    if (_chartMode == ChartViewMode.composition)
                      FilterChip(
                        label: Text(
                          _compositionMuscleVsFat
                              ? 'Músculo (kg) vs Grasa (kg)'
                              : 'Peso (kg) vs % Grasa',
                        ),
                        selected: _compositionMuscleVsFat,
                        onSelected: (v) =>
                            setState(() => _compositionMuscleVsFat = v),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SegmentedButton<TimeFilterKind>(
                      segments: TimeFilterKind.values
                          .map(
                            (k) =>
                                ButtonSegment(value: k, label: Text(k.label)),
                          )
                          .toList(),
                      selected: {_timeKind},
                      onSelectionChanged: (sel) =>
                          setState(() => _timeKind = sel.first),
                    ),
                    if (_timeKind == TimeFilterKind.rolling)
                      Wrap(
                        spacing: 6,
                        children: RollingWindow.values
                            .map(
                              (w) => ChoiceChip(
                                label: Text(w.label),
                                selected: _rollingWindow == w,
                                onSelected: (_) =>
                                    setState(() => _rollingWindow = w),
                              ),
                            )
                            .toList(),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final m in [
                            CalendarPeriodMode.week,
                            CalendarPeriodMode.month,
                            CalendarPeriodMode.year,
                          ])
                            ChoiceChip(
                              label: Text(m.label),
                              selected: _calendarMode == m,
                              onSelected: (_) =>
                                  setState(() => _calendarMode = m),
                            ),
                          IconButton(
                            tooltip: 'Anterior',
                            onPressed: () => _shiftCalendar(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            _calendarLabel(),
                            style: AppTextStyles.numeric(
                              theme.textTheme.labelLarge,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Siguiente',
                            onPressed: () => _shiftCalendar(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: isWide ? 380 : 280,
                  child: primarySeries.isEmpty
                      ? Center(
                          child: Text(
                            'No hay datos en el periodo seleccionado.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        )
                      : _MainAnalyticsChart(
                          mode: _chartMode,
                          primary: primarySeries,
                          secondary: secondarySeries,
                          targetWeightKg: _chartMode == ChartViewMode.weight
                              ? profile?.targetWeightKg
                              : null,
                          compositionMuscleVsFat: _compositionMuscleVsFat,
                        ),
                ),
              ],
            ),
          ),
        );

        final sidePanel = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PeriodSummaryCard(
              stats: stats,
              unit: _chartMode == ChartViewMode.rawSensors ? 'Ω' : 'kg',
              title: 'Resumen estadístico',
            ),
            const SizedBox(height: 16),
            if (latest != null) _RawSensorInspectorCard(latest: latest),
          ],
        );

        if (isWide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: chartCard),
                const SizedBox(width: 20),
                Expanded(flex: 3, child: sidePanel),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [chartCard, const SizedBox(height: 16), sidePanel],
          ),
        );
      },
    );
  }
}

class _MainAnalyticsChart extends StatelessWidget {
  const _MainAnalyticsChart({
    required this.mode,
    required this.primary,
    required this.secondary,
    required this.targetWeightKg,
    required this.compositionMuscleVsFat,
  });

  final ChartViewMode mode;
  final List<ChartPoint> primary;
  final List<ChartPoint> secondary;
  final double? targetWeightKg;
  final bool compositionMuscleVsFat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primarySpots = <FlSpot>[
      for (var i = 0; i < primary.length; i++)
        FlSpot(i.toDouble(), primary[i].value),
    ];

    final allVals = <double>[...primary.map((p) => p.value)];
    if (targetWeightKg != null) allVals.add(targetWeightKg!);

    final bars = <LineChartBarData>[];

    if (mode == ChartViewMode.weight) {
      bars.add(
        LineChartBarData(
          spots: primarySpots,
          isCurved: false,
          color: theme.colorScheme.primary.withValues(alpha: 0.45),
          barWidth: 1.5,
          dotData: FlDotData(show: primary.length <= 45),
        ),
      );
      final smaSpots = <FlSpot>[
        for (var i = 0; i < primary.length; i++)
          if (primary[i].movingAverage != null)
            FlSpot(i.toDouble(), primary[i].movingAverage!),
      ];
      if (smaSpots.isNotEmpty) {
        bars.add(
          LineChartBarData(
            spots: smaSpots,
            isCurved: true,
            color: theme.colorScheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
        );
      }
    } else if (mode == ChartViewMode.rawSensors) {
      bars.add(
        LineChartBarData(
          spots: primarySpots,
          isCurved: true,
          color: theme.colorScheme.primary,
          barWidth: 2.5,
          dotData: FlDotData(show: primary.length <= 35),
        ),
      );
      if (secondary.isNotEmpty) {
        allVals.addAll(secondary.map((p) => p.value));
        bars.add(
          LineChartBarData(
            spots: [
              for (var i = 0; i < secondary.length; i++)
                FlSpot(i.toDouble(), secondary[i].value),
            ],
            isCurved: true,
            color: theme.colorScheme.secondary,
            barWidth: 2.5,
            dotData: FlDotData(show: secondary.length <= 35),
          ),
        );
      }
    } else {
      bars.add(
        LineChartBarData(
          spots: primarySpots,
          isCurved: true,
          color: theme.colorScheme.primary,
          barWidth: 2.5,
          dotData: const FlDotData(show: false),
        ),
      );
      if (secondary.isNotEmpty) {
        allVals.addAll(secondary.map((p) => p.value));
        bars.add(
          LineChartBarData(
            spots: [
              for (var i = 0; i < secondary.length; i++)
                FlSpot(i.toDouble(), secondary[i].value),
            ],
            isCurved: true,
            color: AppColors.warning,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
          ),
        );
      }
    }

    final minY = allVals.reduce(math.min);
    final maxY = allVals.reduce(math.max);
    final pad = math.max(0.8, (maxY - minY) * 0.14);

    return LineChart(
      LineChartData(
        minY: minY - pad,
        maxY: maxY + pad,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (targetWeightKg != null)
              HorizontalLine(
                y: targetWeightKg!,
                color: AppColors.optimal.withValues(alpha: 0.8),
                strokeWidth: 1.5,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  labelResolver: (_) =>
                      'Objetivo ${targetWeightKg!.toStringAsFixed(1)} kg',
                  style: AppTextStyles.numeric(
                    theme.textTheme.labelSmall,
                    color: AppColors.optimal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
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
              reservedSize: 48,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(mode == ChartViewMode.rawSensors ? 0 : 1),
                style: AppTextStyles.numeric(theme.textTheme.labelSmall),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: math.max(1, (primary.length / 5).floorToDouble()),
              getTitlesWidget: (v, _) {
                final idx = v.round();
                if (idx < 0 || idx >= primary.length) {
                  return const SizedBox.shrink();
                }
                final p = primary[idx];
                final label =
                    p.label ??
                    DateFormat('dd/MM').format(p.timestamp.toLocal());
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(label, style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots.map((s) {
              final idx = s.x.round().clamp(0, primary.length - 1);
              final pt = primary[idx];
              final dt =
                  pt.label ??
                  DateFormat('dd/MM/yyyy').format(pt.timestamp.toLocal());
              final prefix = switch (mode) {
                ChartViewMode.weight => s.barIndex == 0 ? 'Peso' : 'SMA 7d',
                ChartViewMode.rawSensors =>
                  s.barIndex == 0 ? '50 kHz' : '250 kHz',
                ChartViewMode.composition =>
                  s.barIndex == 0
                      ? (compositionMuscleVsFat ? 'Músculo' : 'Peso')
                      : (compositionMuscleVsFat ? 'Masa grasa' : '% Grasa'),
              };
              return LineTooltipItem(
                '$prefix: ${s.y.toStringAsFixed(1)}\n$dt',
                AppTextStyles.numeric(
                  theme.textTheme.labelSmall,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: bars,
      ),
    );
  }
}

class _PeriodSummaryCard extends StatelessWidget {
  const _PeriodSummaryCard({
    required this.stats,
    required this.unit,
    required this.title,
  });

  final PeriodSummaryStats? stats;
  final String unit;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (stats == null)
              const Text('Sin datos en el rango actual.')
            else ...[
              _kv(context, 'Registros', '${stats!.count}'),
              _kv(context, 'Mínimo', '${stats!.min.toStringAsFixed(1)} $unit'),
              _kv(context, 'Máximo', '${stats!.max.toStringAsFixed(1)} $unit'),
              _kv(context, 'Media', '${stats!.mean.toStringAsFixed(1)} $unit'),
              _kv(
                context,
                'Mediana',
                '${stats!.median.toStringAsFixed(1)} $unit',
              ),
              _kv(
                context,
                'Desv. estándar',
                '${stats!.stdDev.toStringAsFixed(2)} $unit',
              ),
              _kv(
                context,
                'Cambio neto',
                '${stats!.netChange >= 0 ? '+' : ''}${stats!.netChange.toStringAsFixed(1)} $unit',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Text(
            v,
            style: AppTextStyles.numeric(
              theme.textTheme.bodyMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RawSensorInspectorCard extends StatelessWidget {
  const _RawSensorInspectorCard({required this.latest});

  final Measurement latest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = latest.computedImpedanceRatio;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.sensors, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Inspector de sensores S400',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row(
              context,
              'Impedancia 50 kHz',
              latest.impedance50khzOhm != null
                  ? '${latest.impedance50khzOhm!.toStringAsFixed(1)} Ω'
                  : '—',
            ),
            _row(
              context,
              'Impedancia 250 kHz',
              latest.impedance250khzOhm != null
                  ? '${latest.impedance250khzOhm!.toStringAsFixed(1)} Ω'
                  : '—',
            ),
            _row(
              context,
              'Ratio 250 / 50 kHz',
              ratio != null ? ratio.toStringAsFixed(3) : '—',
            ),
            _row(
              context,
              'Frecuencia cardíaca',
              latest.heartRateBpm != null ? '${latest.heartRateBpm} bpm' : '—',
            ),
            _row(
              context,
              'Body Score',
              latest.bodyScore != null ? '${latest.bodyScore}/100' : '—',
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.numeric(
              theme.textTheme.bodyMedium,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
