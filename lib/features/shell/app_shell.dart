import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/platform_registry.dart';
import '../charts/charts_screen.dart';
import '../history/history_screen.dart';
import '../import_export/import_export_screen.dart';
import '../overview/overview_screen.dart';
import '../settings/settings_screen.dart';
import '../shared/providers.dart';
import '../sync/lan_sync_screen.dart';
import '../weigh_in/quick_weigh_in_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (icon: Icons.dashboard_outlined, active: Icons.dashboard, label: 'Hoy'),
    (
      icon: Icons.show_chart_outlined,
      active: Icons.show_chart,
      label: 'Gráficas',
    ),
    (icon: Icons.history_outlined, active: Icons.history, label: 'Historial'),
    (icon: Icons.settings_outlined, active: Icons.settings, label: 'Ajustes'),
  ];

  Future<void> _launchSimulatedWeighIn() async {
    final profile = ref.read(activeProfileProvider).value;
    if (profile == null) return;
    final latest = ref.read(overviewSummaryProvider).latest;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => QuickWeighInScreen(
          profile: profile,
          referenceWeightKg: latest?.weightKg,
        ),
      ),
    );
  }

  Future<void> _openLanSync() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LanSyncScreen()));
  }

  Future<void> _openImportExport() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ImportExportScreen()));
  }

  Future<void> _quickExportExcel() async {
    final measurements = ref.read(measurementsStreamProvider).value ?? const [];
    if (measurements.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay mediciones para exportar.')),
      );
      return;
    }
    try {
      final path = await ref
          .read(dataExporterProvider)
          .saveXlsxToDocuments(measurements);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel (.xlsx) exportado en: $path')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al exportar Excel: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final theme = Theme.of(context);

    final pages = [
      OverviewScreen(onStartSimulatedWeighIn: _launchSimulatedWeighIn),
      const ChartsScreen(),
      const HistoryScreen(),
      SettingsScreen(onStartSimulatedWeighIn: _launchSimulatedWeighIn),
    ];

    if (isWide) {
      final extended = MediaQuery.sizeOf(context).width >= 1180;
      return CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.keyR, control: true):
              _openLanSync,
          const SingleActivator(LogicalKeyboardKey.keyE, control: true):
              _quickExportExcel,
          const SingleActivator(LogicalKeyboardKey.keyI, control: true):
              _openImportExport,
          const SingleActivator(LogicalKeyboardKey.keyN, control: true):
              _launchSimulatedWeighIn,
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  extended: extended,
                  leading: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.monitor_weight,
                              color: theme.colorScheme.primary,
                              size: 26,
                            ),
                            if (extended) ...[
                              const SizedBox(width: 10),
                              Text(
                                'ScaleS400F',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (extended) ...[
                          const SizedBox(height: 6),
                          Text(
                            PlatformRegistry.platformBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  trailing: extended
                      ? Expanded(
                          child: Align(
                            alignment: Alignment.bottomLeft,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                12,
                                12,
                                16,
                              ),
                              child: Text(
                                'Ctrl+R Sync · Ctrl+E Excel\n'
                                'Ctrl+I Importar · Ctrl+N Pesaje',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.5,
                                  ),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        )
                      : null,
                  destinations: _destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.active),
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(index: _selectedIndex, children: pages),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ScaleS400F'),
        actions: [
          IconButton(
            tooltip: 'Pesaje simulado',
            onPressed: _launchSimulatedWeighIn,
            icon: const Icon(Icons.play_circle_outline),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _launchSimulatedWeighIn,
              icon: const Icon(Icons.monitor_weight_outlined),
              label: const Text('Pesaje'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.active),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
