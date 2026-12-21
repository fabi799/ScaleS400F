import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/body_tape_measurement.dart';
import '../../domain/models/user_profile.dart';
import '../shared/providers.dart';

enum BodyTapeMetric {
  waist('Cintura', Icons.straighten),
  hips('Cadera', Icons.accessibility_new_outlined),
  chest('Pecho', Icons.fitness_center_outlined),
  thigh('Muslo', Icons.directions_run_outlined);

  const BodyTapeMetric(this.label, this.icon);

  final String label;
  final IconData icon;

  double? extract(BodyTapeMeasurement m) {
    return switch (this) {
      BodyTapeMetric.chest => m.chestCm,
      BodyTapeMetric.waist => m.waistCm,
      BodyTapeMetric.hips => m.hipsCm,
      BodyTapeMetric.thigh => m.thighCm,
    };
  }
}

/// Calcula cuántos días han pasado desde la última toma de medidas corporales.
/// Devuelve `null` si aún no hay registros.
int? daysSinceLastBodyTape(
  List<BodyTapeMeasurement> entries, {
  DateTime? nowUtc,
}) {
  if (entries.isEmpty) return null;
  final latest = entries.first.measuredAtUtc.toUtc();
  final refNow = (nowUtc ?? DateTime.now().toUtc()).toUtc();
  return refNow.difference(latest).inDays;
}

/// Diálogo reutilizable para registrar o editar medidas corporales semanales.
Future<bool?> openBodyTapeEntryDialog(
  BuildContext context,
  WidgetRef ref, {
  required UserProfile profile,
  BodyTapeMeasurement? existing,
}) async {
  final chestCtrl = TextEditingController(
    text: existing?.chestCm?.toStringAsFixed(1) ?? '',
  );
  final waistCtrl = TextEditingController(
    text: existing?.waistCm?.toStringAsFixed(1) ?? '',
  );
  final hipsCtrl = TextEditingController(
    text: existing?.hipsCm?.toStringAsFixed(1) ?? '',
  );
  final thighCtrl = TextEditingController(
    text: existing?.thighCm?.toStringAsFixed(1) ?? '',
  );
  final noteCtrl = TextEditingController(text: existing?.note ?? '');
  var selectedDateLocal = (existing?.measuredAtUtc ?? DateTime.now().toUtc())
      .toLocal();
  String? validationError;

  double? parseCm(String raw) {
    final clean = raw.trim().replaceAll(',', '.');
    if (clean.isEmpty) return null;
    final val = double.tryParse(clean);
    if (val == null || val < 20 || val > 250) return double.nan;
    return double.parse(val.toStringAsFixed(1));
  }

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(
          existing == null
              ? 'Registrar medidas semanales'
              : 'Editar medidas corporales',
        ),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDateLocal,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                    );
                    if (picked != null) {
                      setLocal(() {
                        selectedDateLocal = DateTime(
                          picked.year,
                          picked.month,
                          picked.day,
                          selectedDateLocal.hour,
                          selectedDateLocal.minute,
                        );
                      });
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Fecha de toma',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(
                      DateFormat('dd/MM/yyyy').format(selectedDateLocal),
                      style: AppTextStyles.numeric(
                        Theme.of(ctx).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: chestCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Pecho (cm)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: waistCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cintura (cm)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hipsCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cadera (cm)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: thighCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Muslo (cm)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                  ),
                ),
                if (validationError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    validationError!,
                    style: Theme.of(ctx).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(ctx).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final chest = parseCm(chestCtrl.text);
              final waist = parseCm(waistCtrl.text);
              final hips = parseCm(hipsCtrl.text);
              final thigh = parseCm(thighCtrl.text);
              if ([
                chest,
                waist,
                hips,
                thigh,
              ].any((v) => v != null && v.isNaN)) {
                setLocal(
                  () => validationError =
                      'Introduce medidas válidas entre 20 y 250 cm.',
                );
                return;
              }
              if (chest == null &&
                  waist == null &&
                  hips == null &&
                  thigh == null) {
                setLocal(
                  () =>
                      validationError = 'Introduce al menos una medida en cm.',
                );
                return;
              }
              Navigator.of(ctx).pop(true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );

  if (saved == true) {
    final chest = parseCm(chestCtrl.text);
    final waist = parseCm(waistCtrl.text);
    final hips = parseCm(hipsCtrl.text);
    final thigh = parseCm(thighCtrl.text);
    final now = DateTime.now().toUtc();
    final record = BodyTapeMeasurement(
      uuid: existing?.uuid ?? const Uuid().v4(),
      userId: profile.uuid,
      measuredAtUtc: selectedDateLocal.toUtc(),
      updatedAtUtc: now,
      chestCm: chest,
      waistCm: waist,
      hipsCm: hips,
      thighCm: thigh,
      note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
    );
    await ref
        .read(measurementRepositoryProvider)
        .upsertBodyTapeMeasurement(record);
  }

  chestCtrl.dispose();
  waistCtrl.dispose();
  hipsCtrl.dispose();
  thighCtrl.dispose();
  noteCtrl.dispose();
  return saved;
}

class BodyTapeView extends ConsumerStatefulWidget {
  const BodyTapeView({super.key, required this.profile, required this.entries});

  final UserProfile? profile;
  final List<BodyTapeMeasurement> entries;

  @override
  ConsumerState<BodyTapeView> createState() => _BodyTapeViewState();
}

class _BodyTapeViewState extends ConsumerState<BodyTapeView> {
  BodyTapeMetric _selectedMetric = BodyTapeMetric.waist;

  double? _latestValue(BodyTapeMetric metric) {
    for (final e in widget.entries) {
      final v = metric.extract(e);
      if (v != null) return v;
    }
    return null;
  }

  double? _deltaVsPrevious(BodyTapeMetric metric) {
    double? latest;
    for (final e in widget.entries) {
      final v = metric.extract(e);
      if (v == null) continue;
      if (latest == null) {
        latest = v;
      } else {
        return latest - v;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = widget.entries;
    final daysSince = daysSinceLastBodyTape(entries);
    final needsWeeklyCheck = daysSince == null || daysSince >= 7;

    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.straighten,
                  size: 52,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Sin medidas corporales registradas',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Anota semanalmente pecho, cintura, cadera y muslo (cm) para ver tu evolución junto con la báscula S400.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (widget.profile != null)
                  FilledButton.icon(
                    onPressed: () => openBodyTapeEntryDialog(
                      context,
                      ref,
                      profile: widget.profile!,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Registrar medidas'),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final chartEntries = entries
        .where((e) => _selectedMetric.extract(e) != null)
        .toList()
        .reversed
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (needsWeeklyCheck && widget.profile != null) ...[
          Card(
            color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event_repeat_outlined,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Han pasado $daysSince días desde tu última toma semanal.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => openBodyTapeEntryDialog(
                      context,
                      ref,
                      profile: widget.profile!,
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Registrar ahora'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 720 ? 4 : 2;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: constraints.maxWidth >= 720 ? 1.85 : 1.55,
              children: [
                for (final metric in BodyTapeMetric.values)
                  _TapeSummaryCard(
                    metric: metric,
                    latestCm: _latestValue(metric),
                    deltaCm: _deltaVsPrevious(metric),
                    selected: _selectedMetric == metric,
                    onTap: () => setState(() => _selectedMetric = metric),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Evolución · ${_selectedMetric.label} (cm)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final m in BodyTapeMetric.values)
                          ChoiceChip(
                            label: Text(m.label),
                            selected: _selectedMetric == m,
                            onSelected: (_) =>
                                setState(() => _selectedMetric = m),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (chartEntries.length < 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Añade al menos 2 registros de ${_selectedMetric.label.toLowerCase()} para ver la gráfica de evolución.',
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 220,
                    child: _BodyTapeLineChart(
                      entries: chartEntries,
                      metric: _selectedMetric,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Historial de medidas (${entries.length})',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('dd/MM/yyyy')
                                .format(entry.measuredAtUtc.toLocal()),
                            style: AppTextStyles.numeric(
                              theme.textTheme.titleSmall,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (widget.profile != null)
                          IconButton(
                            tooltip: 'Editar',
                            onPressed: () => openBodyTapeEntryDialog(
                              context,
                              ref,
                              profile: widget.profile!,
                              existing: entry,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                        IconButton(
                          tooltip: 'Eliminar',
                          onPressed: () async {
                            final repo = ref.read(
                              measurementRepositoryProvider,
                            );
                            await repo.softDeleteBodyTapeMeasurement(
                              entry.uuid,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Registro de medidas eliminado',
                                ),
                                action: SnackBarAction(
                                  label: 'Deshacer',
                                  onPressed: () => repo
                                      .restoreBodyTapeMeasurement(entry.uuid),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.delete_outline, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        if (entry.chestCm != null)
                          _TapeChip(
                            label: 'Pecho',
                            value: '${entry.chestCm!.toStringAsFixed(1)} cm',
                          ),
                        if (entry.waistCm != null)
                          _TapeChip(
                            label: 'Cintura',
                            value: '${entry.waistCm!.toStringAsFixed(1)} cm',
                          ),
                        if (entry.hipsCm != null)
                          _TapeChip(
                            label: 'Cadera',
                            value: '${entry.hipsCm!.toStringAsFixed(1)} cm',
                          ),
                        if (entry.thighCm != null)
                          _TapeChip(
                            label: 'Muslo',
                            value: '${entry.thighCm!.toStringAsFixed(1)} cm',
                          ),
                      ],
                    ),
                    if (entry.note != null && entry.note!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        entry.note!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TapeSummaryCard extends StatelessWidget {
  const _TapeSummaryCard({
    required this.metric,
    required this.latestCm,
    required this.deltaCm,
    required this.selected,
    required this.onTap,
  });

  final BodyTapeMetric metric;
  final double? latestCm;
  final double? deltaCm;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final deltaText = deltaCm == null
        ? 'Sin previo'
        : '${deltaCm! >= 0 ? '+' : ''}${deltaCm!.toStringAsFixed(1)} cm';
    final deltaColor = deltaCm == null
        ? theme.colorScheme.onSurface.withValues(alpha: 0.55)
        : (metric == BodyTapeMetric.waist && deltaCm! < 0
              ? Colors.green
              : theme.colorScheme.primary);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(metric.icon, size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      metric.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Text(
                latestCm != null ? '${latestCm!.toStringAsFixed(1)} cm' : '—',
                style: AppTextStyles.numeric(
                  theme.textTheme.titleLarge,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                deltaText,
                style: AppTextStyles.numeric(
                  theme.textTheme.labelSmall,
                  color: deltaColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TapeChip extends StatelessWidget {
  const _TapeChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall,
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            TextSpan(
              text: value,
              style: AppTextStyles.numeric(
                theme.textTheme.bodySmall,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BodyTapeLineChart extends StatelessWidget {
  const _BodyTapeLineChart({required this.entries, required this.metric});

  final List<BodyTapeMeasurement> entries;
  final BodyTapeMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spots = <FlSpot>[];
    for (var i = 0; i < entries.length; i++) {
      final value = metric.extract(entries[i]);
      if (value != null) {
        spots.add(FlSpot(i.toDouble(), value));
      }
    }

    final ys = spots.map((s) => s.y).toList();
    final minY = ys.reduce((a, b) => a < b ? a : b);
    final maxY = ys.reduce((a, b) => a > b ? a : b);
    final pad = ((maxY - minY) * 0.25).clamp(1.0, 5.0);

    return LineChart(
      LineChartData(
        minY: (minY - pad).floorToDouble(),
        maxY: (maxY + pad).ceilToDouble(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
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
              reservedSize: 44,
              getTitlesWidget: (val, _) => Text(
                val.toStringAsFixed(0),
                style: AppTextStyles.numeric(theme.textTheme.labelSmall),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: (entries.length / 4).ceilToDouble().clamp(1, 100),
              getTitlesWidget: (val, _) {
                final idx = val.round();
                if (idx < 0 || idx >= entries.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateFormat('dd/MM')
                        .format(entries[idx].measuredAtUtc.toLocal()),
                    style: AppTextStyles.numeric(theme.textTheme.labelSmall),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (items) => items.map((spot) {
              final idx = spot.x.round().clamp(0, entries.length - 1);
              final date = DateFormat('dd/MM/yyyy')
                  .format(entries[idx].measuredAtUtc.toLocal());
              return LineTooltipItem(
                '$date\n${spot.y.toStringAsFixed(1)} cm',
                AppTextStyles.numeric(
                  theme.textTheme.labelSmall,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: theme.colorScheme.primary,
            barWidth: 2.8,
            dotData: const FlDotData(show: true),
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
