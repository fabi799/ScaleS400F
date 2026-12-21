import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/updates/release_update_checker.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/mock_scale_transport.dart';
import '../../platform/platform_registry.dart';
import '../health/health_connect_screen.dart';
import '../import_export/import_export_screen.dart';
import '../onboarding_ble/ble_onboarding_screen.dart';
import '../shared/providers.dart';
import '../sync/lan_sync_screen.dart';
import 'diagnostic_logs_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, required this.onStartSimulatedWeighIn});

  final VoidCallback onStartSimulatedWeighIn;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _targetWeightCtrl = TextEditingController();
  final _targetFatCtrl = TextEditingController();
  Sex _sex = Sex.male;
  String? _loadedProfileUuid;
  bool _busy = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _targetFatCtrl.dispose();
    super.dispose();
  }

  void _syncFromProfile(UserProfile p) {
    if (_loadedProfileUuid == p.uuid) return;
    _loadedProfileUuid = p.uuid;
    _nameCtrl.text = p.name;
    _heightCtrl.text = '${p.heightCm}';
    _targetWeightCtrl.text = p.targetWeightKg?.toStringAsFixed(1) ?? '';
    _targetFatCtrl.text = p.targetFatPercent?.toStringAsFixed(1) ?? '';
    _sex = p.sex;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeProfileProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final simEnabled = ref.watch(simulatorEnabledProvider);
    final transport = ref.watch(scaleTransportProvider);
    final creds = ref.watch(scaleCredentialsProvider).value;

    if (profile != null) {
      _syncFromProfile(profile);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perfil y objetivos',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: 240,
                            child: TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nombre',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 140,
                            child: TextField(
                              controller: _heightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Altura (cm)',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 160,
                            child: TextField(
                              controller: _targetWeightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Peso objetivo (kg)',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 160,
                            child: TextField(
                              controller: _targetFatCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: '% Grasa objetivo',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<Sex>(
                        segments: Sex.values
                            .map(
                              (s) =>
                                  ButtonSegment(value: s, label: Text(s.label)),
                            )
                            .toList(),
                        selected: {_sex},
                        onSelectionChanged: (sel) =>
                            setState(() => _sex = sel.first),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: profile == null || _busy
                            ? null
                            : () => _saveProfile(profile),
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Guardar perfil'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Apariencia y Simulador S400',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Oscuro'),
                            icon: Icon(Icons.dark_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Claro'),
                            icon: Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('Sistema'),
                            icon: Icon(Icons.brightness_auto_outlined),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (sel) => ref
                            .read(themeModeProvider.notifier)
                            .setMode(sel.first),
                      ),
                      const SizedBox(height: 14),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Modo Simulador Xiaomi S400'),
                        subtitle: Text(
                          'Transporte: ${transport.transportName} · Al apagarlo se ocultan los datos demo',
                        ),
                        value: simEnabled,
                        onChanged: (v) => ref
                            .read(simulatorEnabledProvider.notifier)
                            .setEnabled(v),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: widget.onStartSimulatedWeighIn,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Nuevo pesaje'),
                          ),
                          OutlinedButton.icon(
                            onPressed: profile == null || _busy
                                ? null
                                : () => _regenerate12Months(profile),
                            icon: const Icon(Icons.auto_graph),
                            label: const Text('Cargar 12 meses demo'),
                          ),
                          OutlinedButton.icon(
                            onPressed: profile == null || _busy
                                ? null
                                : () => _deleteMockData(profile),
                            icon: const Icon(Icons.delete_sweep_outlined),
                            label: const Text('Eliminar datos de simulación'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _createBackupNow,
                            icon: const Icon(Icons.backup_outlined),
                            label: const Text('Crear backup SQLite'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.bluetooth_searching),
                      title: const Text(
                        'Configurar Xiaomi S400 (Onboarding BLE)',
                      ),
                      subtitle: Text(
                        creds != null && creds.hasValidMac
                            ? 'MAC ${creds.maskedMac} · ${creds.captureMode.title}'
                            : 'Guía paso a paso para MAC, ble_key y login_token (Android)',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const BleOnboardingScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.wifi_tethering),
                      title: const Text(
                        'Sincronización Móvil ↔ PC (LAN Sync Wi-Fi "Plus")',
                      ),
                      subtitle: const Text(
                        'Servidor local Windows (puerto 41401), emparejamiento QR y cifrado AES-256-GCM',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LanSyncScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.import_export_outlined),
                      title: const Text(
                        'Importar / Exportar (.xlsx, .csv, Xiaomi)',
                      ),
                      subtitle: const Text(
                        'Migración de histórico con backup automático y exportación Excel en 1 clic',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ImportExportScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline),
                      title: const Text(
                        'Health Connect · Puente Huawei Health',
                      ),
                      subtitle: const Text(
                        'Escritura automática en Android Health Connect y guía Health Sync',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const HealthConnectScreen(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: const Text('Visor de logs sanitizados'),
                      subtitle: const Text(
                        'Diagnóstico filtrable (BLE, Sync, Import, DB) con enmascaramiento de secretos',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const DiagnosticLogsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estado de plataforma y fases',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('Plataforma: ${PlatformRegistry.platformBadge}'),
                      const SizedBox(height: 4),
                      const Text(
                        '• Fase 1 (completada): SQLite WAL, Simulador 12M, Dashboard S400 y Gráficas.',
                      ),
                      const Text(
                        '• Fase 2 (completada): Protocolo BLE S400 en Dart puro, AndroidBleS400Transport, Pesaje Rápido, Onboarding y Logs sanitizados.',
                      ),
                      const Text(
                        '• Fase 3 (completada): Importador Xiaomi/CSV/XLSX, LAN Sync Wi-Fi "Plus" (ADR-005), exportación Excel/CSV y Android Health Connect.',
                      ),
                      const Text(
                        '• Fase 4 (completada): Calendario mensual, comparador lado a lado, modo invitado, atajos Windows, personalización y release.yml.',
                      ),
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Versión v${ReleaseUpdateChecker.currentAppVersion} · GitHub Releases (${ReleaseUpdateChecker.repoSlug})',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _checkUpdates,
                            icon: const Icon(Icons.system_update_alt_outlined),
                            label: const Text('Buscar actualizaciones'),
                          ),
                        ],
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

  Future<void> _saveProfile(UserProfile current) async {
    setState(() => _busy = true);
    try {
      final updated = current.copyWith(
        name: _nameCtrl.text.trim().isEmpty
            ? current.name
            : _nameCtrl.text.trim(),
        sex: _sex,
        heightCm: int.tryParse(_heightCtrl.text) ?? current.heightCm,
        targetWeightKg: double.tryParse(
          _targetWeightCtrl.text.replaceAll(',', '.'),
        ),
        targetFatPercent: double.tryParse(
          _targetFatCtrl.text.replaceAll(',', '.'),
        ),
        updatedAtUtc: DateTime.now().toUtc(),
      );
      await ref.read(measurementRepositoryProvider).upsertProfile(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado en SQLite local.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _regenerate12Months(UserProfile profile) async {
    setState(() => _busy = true);
    try {
      final mock = MockScaleTransport(
        calculator: ref.read(bodyCompositionCalculatorProvider),
      );
      final items = mock.generate12MonthHistory(profile: profile);
      await ref
          .read(measurementRepositoryProvider)
          .replaceMockHistory(userId: profile.uuid, newItems: items);
      await mock.dispose();
      ref.read(simulatorEnabledProvider.notifier).setEnabled(true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${items.length} pesajes de simulación cargados (12M).',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteMockData(UserProfile profile) async {
    setState(() => _busy = true);
    try {
      final removed = await ref
          .read(measurementRepositoryProvider)
          .deleteMockHistory(profile.uuid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            removed > 0
                ? 'Eliminados $removed pesajes de simulación. Tus datos reales no se han tocado.'
                : 'No había datos de simulación guardados.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkUpdates() async {
    setState(() => _busy = true);
    try {
      final info = await ref
          .read(releaseUpdateCheckerProvider)
          .checkLatestRelease();
      if (!mounted) return;
      final msg = info.hasUpdate
          ? 'Nueva versión disponible: ${info.latestVersion} (${info.releaseUrl})'
          : (info.notesSummary ??
                'Ya estás en la última versión (${info.currentVersion}).');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo consultar GitHub Releases: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createBackupNow() async {
    setState(() => _busy = true);
    try {
      final info = await ref
          .read(backupServiceProvider)
          .createBackup(reason: 'manual');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Backup creado: ${info.fileName}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo crear el backup: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
