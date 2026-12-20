import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/analytics/comparison_engine.dart';
import '../../domain/models/measurement.dart';
import '../shared/providers.dart';

enum _CompareMode {
  dates('Dos fechas'),
  months('Dos meses');

  const _CompareMode(this.label);
  final String label;
}

/// Comparador lado a lado entre dos fechas concretas o dos meses completos
/// con deltas exactos en todas las métricas S400.
class ComparisonView extends ConsumerStatefulWidget {
  const ComparisonView({super.key, required this.measurements});

  final List<Measurement> measurements;

  @override
  ConsumerState<ComparisonView> createState() => _ComparisonViewState();
}

class _ComparisonViewState extends ConsumerState<ComparisonView> {
  _CompareMode _mode = _CompareMode.months;
  String? _dateUuidA;
  String? _dateUuidB;
  DateTime? _monthA;
  DateTime? _monthB;

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(comparisonEngineProvider);
    final valid = widget.measurements.where((m) => !m.isDeleted).toList();
    final months = engine.availableMonths(valid);
    final theme = Theme.of(context);

    if (valid.length < 2) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Se necesitan al menos 2 pesajes para comparar.'),
        ),
      );
    }

    // Valores por defecto coherentes: A = más antiguo, B = más reciente
    _dateUuidB ??= valid.first.uuid;
    _dateUuidA ??= valid[valid.length > 7 ? 7 : valid.length - 1].uuid;
    if (months.isNotEmpty) {
      _monthB ??= months.first;
      _monthA ??= months.length > 1 ? months[1] : months.first;
    }

    ComparisonReport? report;
    if (_mode == _CompareMode.dates) {
      final ma = valid.firstWhere(
        (m) => m.uuid == _dateUuidA,
        orElse: () => valid.last,
      );
      final mb = valid.firstWhere(
        (m) => m.uuid == _dateUuidB,
        orElse: () => valid.first,
      );
      report = engine.compareMeasurements(ma, mb);
    } else if (_monthA != null && _monthB != null) {
      report = engine.compareMonths(
        all: valid,
        monthA: _monthA!,
        monthB: _monthB!,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SegmentedButton<_CompareMode>(
                        segments: _CompareMode.values
                            .map(
                              (m) =>
                                  ButtonSegment(value: m, label: Text(m.label)),
                            )
                            .toList(),
                        selected: {_mode},
                        onSelectionChanged: (sel) =>
                            setState(() => _mode = sel.first),
                      ),
                      const SizedBox(height: 14),
                      if (_mode == _CompareMode.dates)
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _dateDropdown(
                              label: 'Fecha A (Base)',
                              value: _dateUuidA!,
                              items: valid.take(60).toList(),
                              onChanged: (v) => setState(() => _dateUuidA = v),
                            ),
                            _dateDropdown(
                              label: 'Fecha B (Comparar)',
                              value: _dateUuidB!,
                              items: valid.take(60).toList(),
                              onChanged: (v) => setState(() => _dateUuidB = v),
                            ),
                          ],
                        )
                      else if (months.isNotEmpty)
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _monthDropdown(
                              label: 'Mes A (Base)',
                              value: _monthA!,
                              months: months,
                              onChanged: (v) => setState(() => _monthA = v),
                            ),
                            _monthDropdown(
                              label: 'Mes B (Comparar)',
                              value: _monthB!,
                              months: months,
                              onChanged: (v) => setState(() => _monthB = v),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              if (report != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              flex: 4,
                              child: Text(
                                'Métrica',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                report.labelA,
                                textAlign: TextAlign.right,
                                style: AppTextStyles.numeric(
                                  theme.textTheme.labelMedium,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                report.labelB,
                                textAlign: TextAlign.right,
                                style: AppTextStyles.numeric(
                                  theme.textTheme.labelMedium,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Δ Cambio',
                                textAlign: TextAlign.right,
                                style: AppTextStyles.numeric(
                                  theme.textTheme.labelMedium,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        for (final row in report.rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Text(row.definition.title),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    row.valueA != null
                                        ? '${row.valueA!.toStringAsFixed(row.definition.decimals)} ${row.definition.unit}'
                                        : '—',
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.numeric(
                                      theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    row.valueB != null
                                        ? '${row.valueB!.toStringAsFixed(row.definition.decimals)} ${row.definition.unit}'
                                        : '—',
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.numeric(
                                      theme.textTheme.bodyMedium,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    row.delta != null
                                        ? '${row.delta! >= 0 ? '+' : ''}${row.delta!.toStringAsFixed(row.definition.decimals)}'
                                        : '—',
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.numeric(
                                      theme.textTheme.bodyMedium,
                                      fontWeight: FontWeight.w700,
                                      color: row.delta == null
                                          ? null
                                          : (row.delta!.abs() < 0.05
                                                ? AppColors.secondary
                                                : (row.delta! < 0
                                                      ? AppColors.optimal
                                                      : AppColors.warning)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateDropdown({
    required String label,
    required String value,
    required List<Measurement> items,
    required ValueChanged<String?> onChanged,
  }) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    final safeVal = items.any((m) => m.uuid == value)
        ? value
        : items.first.uuid;
    return SizedBox(
      width: 260,
      child: DropdownButtonFormField<String>(
        initialValue: safeVal,
        decoration: InputDecoration(labelText: label),
        items: items
            .map(
              (m) => DropdownMenuItem(
                value: m.uuid,
                child: Text(
                  '${fmt.format(m.measuredAtUtc.toLocal())} (${m.weightKg.toStringAsFixed(1)} kg)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _monthDropdown({
    required String label,
    required DateTime value,
    required List<DateTime> months,
    required ValueChanged<DateTime?> onChanged,
  }) {
    final fmt = DateFormat('MM / yyyy');
    return SizedBox(
      width: 220,
      child: DropdownButtonFormField<DateTime>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: months
            .map((d) => DropdownMenuItem(value: d, child: Text(fmt.format(d))))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
