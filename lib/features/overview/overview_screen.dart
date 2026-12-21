import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/analytics/analytics_engine.dart';
import '../../domain/body_composition/healthy_ranges.dart';
import '../../domain/models/body_tape_measurement.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/metric_definition.dart';
import '../../domain/models/user_profile.dart';
import '../history/body_tape_view.dart';
import '../shared/providers.dart';
import '../sync/lan_sync_screen.dart';
import 'metric_detail_sheet.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key, required this.onStartSimulatedWeighIn});

  final VoidCallback onStartSimulatedWeighIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(activeProfileProvider);
    final measurementsAsync = ref.watch(measurementsStreamProvider);
    final bodyTapeEntries =
        ref.watch(bodyTapeMeasurementsStreamProvider).value ?? const [];
    final summary = ref.watch(overviewSummaryProvider);
    final customization = ref.watch(dashboardCustomizationProvider);

    return profileAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error al cargar perfil: $err')),
      data: (profile) {
        if (profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final measurements = measurementsAsync.value ?? const <Measurement>[];
        final latest = summary.latest;

        if (latest == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monitor_weight_outlined, size: 56),
                  const SizedBox(height: 12),
                  Text(
                    'Aún no hay pesajes reales registrados',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Súbete a la báscula S400, importa tu histórico de Xiaomi desde Ajustes o activa el Modo Simulador si quieres ver datos de prueba.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onStartSimulatedWeighIn,
                    icon: const Icon(Icons.monitor_weight_outlined),
                    label: const Text('Nuevo pesaje'),
                  ),
                ],
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            final crossAxisCount = constraints.maxWidth >= 1200
                ? 4
                : (constraints.maxWidth >= 750 ? 3 : 2);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.all(isWide ? 24 : 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _HeroOverviewCard(
                        summary: summary,
                        profile: profile,
                        showGoals: customization.showHeroGoals,
                        onStartSimulatedWeighIn: onStartSimulatedWeighIn,
                        onCustomizeDashboard: () =>
                            _openCustomizeSheet(context, ref),
                      ),
                      const SizedBox(height: 14),
                      _WeeklyBodyTapeBanner(
                        entries: bodyTapeEntries,
                        onRegister: () => openBodyTapeEntryDialog(
                          context,
                          ref,
                          profile: profile,
                        ),
                      ),
                      const SizedBox(height: 20),
                      for (final category in MetricCategory.values) ...[
                        if (allMetricDefinitions
                            .where(
                              (d) =>
                                  d.category == category &&
                                  !customization.hiddenMetricIds.contains(d.id),
                            )
                            .isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  category.label,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '(pulsa cualquier tarjeta para detalle)',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.55),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Builder(
                            builder: (context) {
                              final visibleDefs = allMetricDefinitions
                                  .where(
                                    (d) =>
                                        d.category == category &&
                                        !customization.hiddenMetricIds.contains(
                                          d.id,
                                        ),
                                  )
                                  .toList();
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxisCount,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: isWide ? 1.85 : 1.55,
                                    ),
                                itemCount: visibleDefs.length,
                                itemBuilder: (context, index) {
                                  final def = visibleDefs[index];
                                  return _MetricCard(
                                    definition: def,
                                    latest: latest,
                                    profile: profile,
                                    onTap: () => _openDetail(
                                      context,
                                      def,
                                      profile,
                                      measurements,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openCustomizeSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => Consumer(
        builder: (ctx, innerRef, _) {
          final state = innerRef.watch(dashboardCustomizationProvider);
          final notifier = innerRef.read(
            dashboardCustomizationProvider.notifier,
          );
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Personalizar Dashboard',
                      style: Theme.of(ctx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: notifier.resetAll,
                      child: const Text('Restaurar todo'),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mostrar barras de objetivos'),
                  value: state.showHeroGoals,
                  onChanged: notifier.setShowHeroGoals,
                ),
                const Divider(),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final def in allMetricDefinitions)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(def.title),
                          subtitle: Text(def.category.label),
                          value: !state.hiddenMetricIds.contains(def.id),
                          onChanged: (_) => notifier.toggleMetric(def.id),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetail(
    BuildContext context,
    MetricDefinition def,
    UserProfile profile,
    List<Measurement> measurements,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 760),
      builder: (_) => MetricDetailSheet(
        definition: def,
        profile: profile,
        measurements: measurements,
      ),
    );
  }
}

class _HeroOverviewCard extends StatelessWidget {
  const _HeroOverviewCard({
    required this.summary,
    required this.profile,
    required this.showGoals,
    required this.onStartSimulatedWeighIn,
    required this.onCustomizeDashboard,
  });

  final OverviewSummary summary;
  final UserProfile profile;
  final bool showGoals;
  final VoidCallback onStartSimulatedWeighIn;
  final VoidCallback onCustomizeDashboard;

  @override
  Widget build(BuildContext context) {
    final latest = summary.latest!;
    final theme = Theme.of(context);
    final dateText = DateFormat('dd/MM/yyyy · HH:mm')
        .format(latest.measuredAtUtc.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${profile.name} · Último pesaje · $dateText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.65,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          latest.weightKg.toStringAsFixed(1),
                          style: AppTextStyles.numeric(
                            theme.textTheme.displayMedium,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'kg',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: Icon(
                        latest.captureSource == CaptureSource.mock
                            ? Icons.science_outlined
                            : Icons.storage_outlined,
                        size: 16,
                        color: latest.captureSource == CaptureSource.mock
                            ? AppColors.warning
                            : null,
                      ),
                      backgroundColor:
                          latest.captureSource == CaptureSource.mock
                          ? AppColors.warning.withValues(alpha: 0.16)
                          : null,
                      label: Text(
                        latest.captureSource == CaptureSource.mock
                            ? 'Datos de simulación'
                            : latest.captureSource.label,
                        style: latest.captureSource == CaptureSource.mock
                            ? const TextStyle(
                                color: AppColors.warning,
                                fontWeight: FontWeight.w700,
                              )
                            : null,
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.wifi_tethering, size: 16),
                      label: const Text('LAN Sync Wi-Fi'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LanSyncScreen(),
                          ),
                        );
                      },
                    ),
                    FilledButton.tonalIcon(
                      onPressed: onStartSimulatedWeighIn,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Pesaje'),
                    ),
                    IconButton(
                      tooltip: 'Personalizar Dashboard',
                      onPressed: onCustomizeDashboard,
                      icon: const Icon(Icons.tune_outlined),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _DeltaBadge(
                  label: 'Tendencia SMA 7d',
                  value: summary.sma7d != null
                      ? '${summary.sma7d!.toStringAsFixed(1)} kg'
                      : '—',
                  color: theme.colorScheme.primary,
                ),
                _DeltaBadge(
                  label: 'vs. ayer',
                  value: _fmtDelta(summary.deltaVsYesterday, 'kg'),
                  color: _deltaColor(summary.deltaVsYesterday),
                ),
                _DeltaBadge(
                  label: 'vs. media 7d',
                  value: _fmtDelta(summary.deltaVsSma7d, 'kg'),
                  color: _deltaColor(summary.deltaVsSma7d),
                ),
                _DeltaBadge(
                  label: 'vs. hace 30d',
                  value: _fmtDelta(summary.deltaVs30d, 'kg'),
                  color: _deltaColor(summary.deltaVs30d),
                ),
                _DeltaBadge(
                  label: 'Racha',
                  value: '${summary.streakDays} días',
                  color: AppColors.secondary,
                ),
                _DeltaBadge(
                  label: 'Ritmo estimado',
                  value: summary.weeklyPaceKg != null
                      ? '${summary.weeklyPaceKg! >= 0 ? '+' : ''}${summary.weeklyPaceKg!.toStringAsFixed(2)} kg/sem'
                      : '—',
                  color: AppColors.purple,
                ),
              ],
            ),
            if (showGoals &&
                (profile.targetWeightKg != null ||
                    profile.targetFatPercent != null)) ...[
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 12),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  if (profile.targetWeightKg != null)
                    SizedBox(
                      width: 260,
                      child: _GoalProgressBar(
                        title:
                            'Peso objetivo: ${profile.targetWeightKg!.toStringAsFixed(1)} kg',
                        progress: summary.weightGoalProgress ?? 0.0,
                        subtitle:
                            'Restante: ${(latest.weightKg - profile.targetWeightKg!).toStringAsFixed(1)} kg',
                      ),
                    ),
                  if (profile.targetFatPercent != null &&
                      latest.fatPercent != null)
                    SizedBox(
                      width: 260,
                      child: _GoalProgressBar(
                        title:
                            '% Grasa objetivo: ${profile.targetFatPercent!.toStringAsFixed(1)} %',
                        progress: summary.fatGoalProgress ?? 0.0,
                        subtitle:
                            'Actual: ${latest.fatPercent!.toStringAsFixed(1)} %',
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _fmtDelta(double? v, String unit) {
    if (v == null) return '—';
    final sign = v >= 0 ? '+' : '';
    return '$sign${v.toStringAsFixed(1)} $unit';
  }

  static Color _deltaColor(double? v) {
    if (v == null) return AppColors.secondary;
    if (v.abs() < 0.15) return AppColors.secondary;
    return v < 0 ? AppColors.optimal : AppColors.warning;
  }
}

class _DeltaBadge extends StatelessWidget {
  const _DeltaBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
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
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTextStyles.numeric(
              theme.textTheme.titleSmall,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalProgressBar extends StatelessWidget {
  const _GoalProgressBar({
    required this.title,
    required this.progress,
    required this.subtitle,
  });

  final String title;
  final double progress;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$pct %',
              style: AppTextStyles.numeric(
                theme.textTheme.labelMedium,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: progress, minHeight: 8),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTextStyles.numeric(
            theme.textTheme.bodySmall,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends ConsumerWidget {
  const _MetricCard({
    required this.definition,
    required this.latest,
    required this.profile,
    required this.onTap,
  });

  final MetricDefinition definition;
  final Measurement latest;
  final UserProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final eval = ref
        .watch(healthyRangeEvaluatorProvider)
        .evaluate(
          metricId: definition.id,
          value: definition.extractValue(latest),
          profile: profile,
        );
    final dotColor = switch (eval?.zone) {
      RangeZone.low => AppColors.secondary,
      RangeZone.optimal => AppColors.optimal,
      RangeZone.high => AppColors.warning,
      null => theme.colorScheme.primary,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      definition.shortTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.72,
                        ),
                      ),
                    ),
                  ),
                  if (eval != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: dotColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        eval.zone.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: dotColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                definition.formatValue(latest),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.numeric(
                  theme.textTheme.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyBodyTapeBanner extends StatelessWidget {
  const _WeeklyBodyTapeBanner({
    required this.entries,
    required this.onRegister,
  });

  final List<BodyTapeMeasurement> entries;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = daysSinceLastBodyTape(entries);
    final overdue = days == null || days >= 7;
    final latest = entries.isNotEmpty ? entries.first : null;

    final summaryParts = <String>[];
    if (latest?.waistCm != null) {
      summaryParts.add('Cintura ${latest!.waistCm!.toStringAsFixed(1)} cm');
    }
    if (latest?.hipsCm != null) {
      summaryParts.add('Cadera ${latest!.hipsCm!.toStringAsFixed(1)} cm');
    }
    if (latest?.chestCm != null) {
      summaryParts.add('Pecho ${latest!.chestCm!.toStringAsFixed(1)} cm');
    }
    if (latest?.thighCm != null) {
      summaryParts.add('Muslo ${latest!.thighCm!.toStringAsFixed(1)} cm');
    }

    final subtitle = overdue
        ? (days == null
              ? 'Sin medidas semanales todavía (pecho, cintura, cadera, muslo).'
              : 'Han pasado $days días desde tu última toma semanal.')
        : (summaryParts.isNotEmpty
              ? '${summaryParts.join(' · ')} (${DateFormat('dd/MM').format(latest!.measuredAtUtc.toLocal())})'
              : 'Medidas semanales al día');

    return Card(
      color: overdue
          ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.35)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  overdue ? Icons.event_repeat_outlined : Icons.straighten,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Medidas corporales semanales',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.numeric(
                          theme.textTheme.bodySmall,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            FilledButton.tonalIcon(
              onPressed: onRegister,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Registrar medidas'),
            ),
          ],
        ),
      ),
    );
  }
}
