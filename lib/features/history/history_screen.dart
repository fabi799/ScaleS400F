import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';
import '../shared/providers.dart';
import 'body_tape_view.dart';
import 'calendar_history_view.dart';
import 'comparison_view.dart';

enum _HistorySubView {
  list('Lista'),
  calendar('Calendario'),
  compare('Comparador'),
  tape('Medidas');

  const _HistorySubView(this.label);
  final String label;
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

enum _SourceGroupFilter { ble, imported, manual, mock }

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _tagFilter;
  _SourceGroupFilter? _sourceFilter;
  _HistorySubView _subView = _HistorySubView.list;

  bool _matchesSource(Measurement m, _SourceGroupFilter filter) {
    return switch (filter) {
      _SourceGroupFilter.ble =>
        m.captureSource == CaptureSource.bleGattLive ||
            m.captureSource == CaptureSource.bleGattOffline ||
            m.captureSource == CaptureSource.blePassive,
      _SourceGroupFilter.imported => m.captureSource == CaptureSource.imported,
      _SourceGroupFilter.manual => m.captureSource == CaptureSource.manual,
      _SourceGroupFilter.mock => m.captureSource == CaptureSource.mock,
    };
  }

  @override
  Widget build(BuildContext context) {
    final measurements =
        ref.watch(measurementsStreamProvider).value ?? const [];
    final tapeEntries =
        ref.watch(bodyTapeMeasurementsStreamProvider).value ?? const [];
    final profile = ref.watch(activeProfileProvider).value;
    final showMock = ref.watch(simulatorEnabledProvider);
    final theme = Theme.of(context);

    final filtered = measurements.where((m) {
      if (_tagFilter != null && !m.tags.contains(_tagFilter)) return false;
      if (_sourceFilter != null && !_matchesSource(m, _sourceFilter!)) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<_HistorySubView>(
                  showSelectedIcon: false,
                  segments: _HistorySubView.values
                      .map((v) => ButtonSegment(value: v, label: Text(v.label)))
                      .toList(),
                  selected: {_subView},
                  onSelectionChanged: (sel) =>
                      setState(() => _subView = sel.first),
                ),
              ),
              if (profile != null)
                FilledButton.tonalIcon(
                  onPressed: () => _subView == _HistorySubView.tape
                      ? openBodyTapeEntryDialog(context, ref, profile: profile)
                      : _openManualEntryDialog(context, profile),
                  icon: Icon(
                    _subView == _HistorySubView.tape
                        ? Icons.straighten
                        : Icons.add,
                  ),
                  label: Text(
                    _subView == _HistorySubView.tape
                        ? 'Registrar medidas'
                        : 'Manual',
                  ),
                ),
            ],
          ),
        ),
        if (_subView == _HistorySubView.list) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Todas'),
                    selected: _tagFilter == null && _sourceFilter == null,
                    onSelected: (_) => setState(() {
                      _tagFilter = null;
                      _sourceFilter = null;
                    }),
                  ),
                  for (final tag in ['Ayunas', 'Post-entreno', 'Post-comida'])
                    FilterChip(
                      label: Text(tag),
                      selected: _tagFilter == tag,
                      onSelected: (sel) =>
                          setState(() => _tagFilter = sel ? tag : null),
                    ),
                  FilterChip(
                    label: const Text('Báscula BLE'),
                    selected: _sourceFilter == _SourceGroupFilter.ble,
                    onSelected: (sel) => setState(
                      () => _sourceFilter = sel ? _SourceGroupFilter.ble : null,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Importado'),
                    selected: _sourceFilter == _SourceGroupFilter.imported,
                    onSelected: (sel) => setState(
                      () => _sourceFilter = sel
                          ? _SourceGroupFilter.imported
                          : null,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Manual'),
                    selected: _sourceFilter == _SourceGroupFilter.manual,
                    onSelected: (sel) => setState(
                      () => _sourceFilter = sel
                          ? _SourceGroupFilter.manual
                          : null,
                    ),
                  ),
                  if (showMock)
                    FilterChip(
                      label: const Text('Simulador'),
                      selected: _sourceFilter == _SourceGroupFilter.mock,
                      onSelected: (sel) => setState(
                        () => _sourceFilter = sel
                            ? _SourceGroupFilter.mock
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No hay registros que coincidan con el filtro.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final m = filtered[index];
                      return _HistoryRowCard(
                        measurement: m,
                        onToggleOutlier: () async {
                          await ref
                              .read(measurementRepositoryProvider)
                              .toggleOutlier(m.uuid, isOutlier: !m.isOutlier);
                        },
                        onDelete: () async {
                          final repo = ref.read(measurementRepositoryProvider);
                          await repo.softDeleteMeasurement(m.uuid);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Pesaje de ${m.weightKg.toStringAsFixed(1)} kg eliminado',
                              ),
                              action: SnackBarAction(
                                label: 'Deshacer',
                                onPressed: () =>
                                    repo.restoreMeasurement(m.uuid),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ] else if (_subView == _HistorySubView.calendar)
          Expanded(child: CalendarHistoryView(measurements: measurements))
        else if (_subView == _HistorySubView.compare)
          Expanded(child: ComparisonView(measurements: measurements))
        else
          Expanded(
            child: BodyTapeView(profile: profile, entries: tapeEntries),
          ),
      ],
    );
  }

  Future<void> _openManualEntryDialog(
    BuildContext context,
    UserProfile profile,
  ) async {
    final weightCtrl = TextEditingController(text: '76.5');
    final impCtrl = TextEditingController(text: '480');
    final noteCtrl = TextEditingController();
    var selectedTag = 'Ayunas';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Registrar pesaje manual'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: weightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Peso (kg)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: impCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Impedancia 50 kHz (Ω, opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Ayunas', 'Post-entreno', 'Post-comida']
                      .map(
                        (tag) => ChoiceChip(
                          label: Text(tag),
                          selected: selectedTag == tag,
                          onSelected: (_) => setLocal(() => selectedTag = tag),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final weight = double.tryParse(weightCtrl.text.replaceAll(',', '.'));
    if (weight == null || weight < 10 || weight > 300) return;

    final imp50 = double.tryParse(impCtrl.text.replaceAll(',', '.'));
    final now = DateTime.now().toUtc();
    final calc = ref.read(bodyCompositionCalculatorProvider);
    final comp = imp50 != null && imp50 > 100
        ? calc.compute(
            weightKg: weight,
            impedance50khzOhm: imp50,
            profile: profile,
            at: now,
          )
        : null;

    final m = Measurement(
      uuid: const Uuid().v4(),
      userId: profile.uuid,
      measuredAtUtc: now,
      updatedAtUtc: now,
      sourceDeviceId: 'manual-local',
      captureSource: CaptureSource.manual,
      evaluationSource: comp != null
          ? EvaluationSource.formulaFallback
          : EvaluationSource.manual,
      weightKg: weight,
      bmi:
          comp?.bmi ??
          double.parse(
            (weight / ((profile.heightCm / 100) * (profile.heightCm / 100)))
                .toStringAsFixed(1),
          ),
      fatPercent: comp?.fatPercent,
      fatMassKg: comp?.fatMassKg,
      muscleMassKg: comp?.muscleMassKg,
      musclePercent: comp?.musclePercent,
      fatFreeMassKg: comp?.fatFreeMassKg,
      waterPercent: comp?.waterPercent,
      waterMassKg: comp?.waterMassKg,
      boneMassKg: comp?.boneMassKg,
      bonePercent: comp?.bonePercent,
      visceralFat: comp?.visceralFat,
      proteinPercent: comp?.proteinPercent,
      proteinMassKg: comp?.proteinMassKg,
      bmrKcalDay: comp?.bmrKcalDay,
      idealWeightKg: comp?.idealWeightKg,
      metabolicAgeYears: comp?.metabolicAgeYears,
      bodyTypeCode: comp?.bodyTypeCode,
      bodyTypeName: comp?.bodyTypeName,
      bodyScore: comp?.bodyScore,
      impedance50khzOhm: imp50,
      tags: [selectedTag],
      note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
    );

    await ref.read(measurementRepositoryProvider).upsertMeasurement(m);
  }
}

class _HistoryRowCard extends StatelessWidget {
  const _HistoryRowCard({
    required this.measurement,
    required this.onToggleOutlier,
    required this.onDelete,
  });

  final Measurement measurement;
  final VoidCallback onToggleOutlier;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('dd/MM/yyyy · HH:mm')
        .format(measurement.measuredAtUtc.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${measurement.weightKg.toStringAsFixed(1)} kg',
                  style: AppTextStyles.numeric(
                    theme.textTheme.titleLarge,
                    fontWeight: FontWeight.w800,
                    color: measurement.isOutlier
                        ? AppColors.warning
                        : theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  dateStr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _SourceOriginChip(source: measurement.captureSource),
                  if (measurement.fatPercent != null)
                    Chip(
                      label: Text(
                        'Grasa ${measurement.fatPercent!.toStringAsFixed(1)}%',
                      ),
                    ),
                  if (measurement.muscleMassKg != null)
                    Chip(
                      label: Text(
                        'Músculo ${measurement.muscleMassKg!.toStringAsFixed(1)} kg',
                      ),
                    ),
                  if (measurement.bodyScore != null)
                    Chip(label: Text('Score ${measurement.bodyScore}')),
                  for (final tag in measurement.tags) Chip(label: Text(tag)),
                  if (measurement.isOutlier)
                    const Chip(
                      avatar: Icon(Icons.flag, size: 14),
                      label: Text('Atípico'),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: measurement.isOutlier
                  ? 'Incluir en tendencia'
                  : 'Marcar como atípico',
              onPressed: onToggleOutlier,
              icon: Icon(
                measurement.isOutlier ? Icons.flag : Icons.outlined_flag,
                color: measurement.isOutlier ? AppColors.warning : null,
              ),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceOriginChip extends StatelessWidget {
  const _SourceOriginChip({required this.source});

  final CaptureSource source;

  @override
  Widget build(BuildContext context) {
    final isMock = source == CaptureSource.mock;
    final icon = switch (source) {
      CaptureSource.bleGattLive ||
      CaptureSource.bleGattOffline ||
      CaptureSource.blePassive => Icons.bluetooth,
      CaptureSource.imported => Icons.file_download_done,
      CaptureSource.manual => Icons.edit_outlined,
      CaptureSource.mock => Icons.science_outlined,
    };

    return Chip(
      avatar: Icon(icon, size: 14, color: isMock ? AppColors.warning : null),
      backgroundColor: isMock
          ? AppColors.warning.withValues(alpha: 0.16)
          : null,
      label: Text(
        source.label,
        style: isMock
            ? const TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              )
            : null,
      ),
    );
  }
}
