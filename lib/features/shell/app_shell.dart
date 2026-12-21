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

  Future<void> _openQuickFullExportDialog() async {
    String? savedPath;
    String? statusMsg;
    var busy = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Exportar copia completa'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Incluye perfiles, pesajes, etiquetas, medidas corporales semanales y ajustes no sensibles. '
                  'No incluye claves BLE ni secretos de LAN Sync.',
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              setLocal(() {
                                busy = true;
                                statusMsg = null;
                              });
                              try {
                                final res = await ref
                                    .read(fullBackupServiceProvider)
                                    .exportSqliteBackup();
                                if (!ctx.mounted) return;
                                setLocal(() {
                                  savedPath = res.path;
                                  statusMsg =
                                      'Copia SQLite guardada (${(res.sizeBytes / 1024).toStringAsFixed(1)} KB):\n${res.path}';
                                });
                              } catch (e) {
                                if (!ctx.mounted) return;
                                setLocal(
                                  () =>
                                      statusMsg = 'Error exportando SQLite: $e',
                                );
                              } finally {
                                if (ctx.mounted) setLocal(() => busy = false);
                              }
                            },
                      icon: const Icon(Icons.storage_outlined),
                      label: const Text('Copia SQLite (.sqlite)'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: busy
                          ? null
                          : () async {
                              setLocal(() {
                                busy = true;
                                statusMsg = null;
                              });
                              try {
                                final res = await ref
                                    .read(fullBackupServiceProvider)
                                    .exportJsonBackup();
                                if (!ctx.mounted) return;
                                setLocal(() {
                                  savedPath = res.path;
                                  statusMsg =
                                      'Copia JSON guardada (${(res.sizeBytes / 1024).toStringAsFixed(1)} KB):\n${res.path}';
                                });
                              } catch (e) {
                                if (!ctx.mounted) return;
                                setLocal(
                                  () => statusMsg = 'Error exportando JSON: $e',
                                );
                              } finally {
                                if (ctx.mounted) setLocal(() => busy = false);
                              }
                            },
                      icon: const Icon(Icons.data_object_outlined),
                      label: const Text('Copia JSON (.json)'),
                    ),
                  ],
                ),
                if (busy) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(),
                ],
                if (statusMsg != null) ...[
                  const SizedBox(height: 14),
                  Text(statusMsg!, style: Theme.of(ctx).textTheme.bodySmall),
                ],
              ],
            ),
          ),
          actions: [
            if (savedPath != null && PlatformRegistry.isWindowsDesktop)
              FilledButton.tonalIcon(
                onPressed: () => ref
                    .read(fullBackupServiceProvider)
                    .openContainingFolder(savedPath!),
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Abrir carpeta'),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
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
          const SingleActivator(
            LogicalKeyboardKey.keyE,
            control: true,
            shift: true,
          ): _openQuickFullExportDialog,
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
                  trailing: Expanded(
                    child: Align(
                      alignment: extended
                          ? Alignment.bottomLeft
                          : Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: extended
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: [
                            if (PlatformRegistry.isWindowsDesktop) ...[
                              if (extended)
                                FilledButton.tonalIcon(
                                  onPressed: _openQuickFullExportDialog,
                                  icon: const Icon(
                                    Icons.backup_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Exportar todo'),
                                )
                              else
                                IconButton.filledTonal(
                                  tooltip: 'Exportar todo (Ctrl+Shift+E)',
                                  onPressed: _openQuickFullExportDialog,
                                  icon: const Icon(Icons.backup_outlined),
                                ),
                              if (extended) const SizedBox(height: 12),
                            ],
                            if (extended)
                              Text(
                                'Ctrl+R Sync · Ctrl+E Excel\n'
                                'Ctrl+Shift+E Backup · Ctrl+I Import\n'
                                'Ctrl+N Pesaje',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.5,
                                  ),
                                  height: 1.4,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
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
