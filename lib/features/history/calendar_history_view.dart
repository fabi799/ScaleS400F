import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/measurement.dart';
import '../shared/providers.dart';

/// Vista Calendario mensual marcando días con pesaje y mostrando el detalle
/// del día seleccionado.
class CalendarHistoryView extends ConsumerStatefulWidget {
  const CalendarHistoryView({super.key, required this.measurements});

  final List<Measurement> measurements;

  @override
  ConsumerState<CalendarHistoryView> createState() =>
      _CalendarHistoryViewState();
}

class _CalendarHistoryViewState extends ConsumerState<CalendarHistoryView> {
  late DateTime _visibleMonth;
  int? _selectedDay;

  @override
  void initState() {
    super.initState();
    final latest = widget.measurements.isNotEmpty
        ? widget.measurements.first.measuredAtUtc.toLocal()
        : DateTime.now();
    _visibleMonth = DateTime(latest.year, latest.month);
    _selectedDay = latest.day;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(comparisonEngineProvider);
    final byDay = engine.groupByLocalDay(
      all: widget.measurements,
      year: _visibleMonth.year,
      month: _visibleMonth.month,
    );
    final theme = Theme.of(context);

    final firstWeekday = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    ).weekday; // 1 = Mon .. 7 = Sun
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final leadingBlanks = firstWeekday - 1;
    final totalCells = leadingBlanks + daysInMonth;

    final selectedItems = _selectedDay != null
        ? (byDay[_selectedDay!] ?? const <Measurement>[])
        : const <Measurement>[];

    const weekDays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Mes anterior',
                            onPressed: () => _shiftMonth(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Text(
                            DateFormat('MM / yyyy').format(_visibleMonth),
                            style: AppTextStyles.numeric(
                              theme.textTheme.titleMedium,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Mes siguiente',
                            onPressed: () => _shiftMonth(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: weekDays
                            .map(
                              (d) => Expanded(
                                child: Center(
                                  child: Text(
                                    d,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 7,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                              childAspectRatio: 1.05,
                            ),
                        itemCount: totalCells,
                        itemBuilder: (context, idx) {
                          if (idx < leadingBlanks) {
                            return const SizedBox.shrink();
                          }
                          final day = idx - leadingBlanks + 1;
                          final dayItems = byDay[day] ?? const <Measurement>[];
                          final hasData = dayItems.isNotEmpty;
                          final hasOutlier = dayItems.any((m) => m.isOutlier);
                          final isSelected = _selectedDay == day;

                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _selectedDay = day),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary.withValues(
                                        alpha: 0.25,
                                      )
                                    : (hasData
                                          ? theme
                                                .colorScheme
                                                .surfaceContainerHighest
                                          : null),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : (hasOutlier
                                            ? AppColors.warning
                                            : theme.colorScheme.outline
                                                  .withValues(alpha: 0.45)),
                                ),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: AppTextStyles.numeric(
                                      theme.textTheme.labelMedium,
                                      fontWeight: hasData
                                          ? FontWeight.w800
                                          : FontWeight.w400,
                                    ),
                                  ),
                                  if (hasData)
                                    Text(
                                      dayItems.first.weightKg.toStringAsFixed(
                                        1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.numeric(
                                        theme.textTheme.labelSmall,
                                        fontSize: 10,
                                        color: hasOutlier
                                            ? AppColors.warning
                                            : theme.colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedDay != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Día $_selectedDay/${_visibleMonth.month.toString().padLeft(2, '0')}/${_visibleMonth.year}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (selectedItems.isEmpty)
                          const Text('Sin pesajes registrados este día.')
                        else
                          for (final m in selectedItems)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${m.weightKg.toStringAsFixed(1)} kg'
                                '${m.fatPercent != null ? ' · Grasa ${m.fatPercent!.toStringAsFixed(1)}%' : ''}'
                                '${m.bodyScore != null ? ' · Score ${m.bodyScore}' : ''}',
                                style: AppTextStyles.numeric(
                                  theme.textTheme.titleSmall,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${DateFormat('HH:mm').format(m.measuredAtUtc.toLocal())} · ${m.captureSource.label}'
                                '${m.note != null ? ' · ${m.note}' : ''}',
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
