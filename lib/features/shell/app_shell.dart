import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../platform/platform_registry.dart';
import '../charts/charts_screen.dart';
import '../history/history_screen.dart';
import '../overview/overview_screen.dart';
import '../settings/settings_screen.dart';
import '../shared/providers.dart';
import '../weigh_in/simulated_weigh_in_dialog.dart';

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
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SimulatedWeighInDialog(
        profile: profile,
        referenceWeightKg: latest?.weightKg,
      ),
    );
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
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              extended: MediaQuery.sizeOf(context).width >= 1180,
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
                        if (MediaQuery.sizeOf(context).width >= 1180) ...[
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
                    if (MediaQuery.sizeOf(context).width >= 1180) ...[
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
