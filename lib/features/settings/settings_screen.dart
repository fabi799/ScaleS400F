import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/updates/release_update_checker.dart';
import '../../core/updates/release_update_installer.dart';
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
  DateTime _birthDate = DateTime.utc(1992, 6, 15);
  String? _loadedProfileSignature;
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
    final sig = '${p.uuid}@${p.updatedAtUtc.microsecondsSinceEpoch}';
    if (_loadedProfileSignature == sig) return;
    _loadedProfileSignature = sig;
    _nameCtrl.text = p.name;
    _heightCtrl.text = '${p.heightCm}';
    _targetWeightCtrl.text = p.targetWeightKg?.toStringAsFixed(1) ?? '';
    _targetFatCtrl.text = p.targetFatPercent?.toStringAsFixed(1) ?? '';
    _sex = p.sex;
    _birthDate = p.birthDate;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeProfileProvider).value;
    final activeTheme = ref.watch(themePresetProvider);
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
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SegmentedButton<Sex>(
                            segments: Sex.values
                                .map(
                                  (s) => ButtonSegment(
                                    value: s,
                                    label: Text(s.label),
                                  ),
                                )
                                .toList(),
                            selected: {_sex},
                            onSelectionChanged: (sel) =>
                                setState(() => _sex = sel.first),
                          ),
                          OutlinedButton.icon(
                            onPressed: _pickBirthDate,
                            icon: const Icon(Icons.cake_outlined),
                            label: Text(
                              'Nacimiento: ${DateFormat('dd/MM/yyyy').format(_birthDate.toLocal())}',
                            ),
                          ),
                        ],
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
                        'Apariencia, Temas y Simulador S400',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: _ThemeSwatchPreview(preset: activeTheme),
                        title: Text('Tema visual · ${activeTheme.name}'),
                        subtitle: Text(
                          '${activeTheme.categoryTag} — ${activeTheme.description}',
                        ),
                        trailing: FilledButton.tonalIcon(
                          onPressed: () => _openThemePicker(activeTheme),
                          icon: const Icon(Icons.palette_outlined),
                          label: const Text('Elegir tema'),
                        ),
                        onTap: () => _openThemePicker(activeTheme),
                      ),
                      const Divider(height: 20),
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
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _restoreBackupDialog,
                            icon: const Icon(Icons.restore_outlined),
                            label: const Text('Restaurar backup SQLite'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _importExternalFullBackup,
                            icon: const Icon(Icons.restore_page_outlined),
                            label: const Text('Importar / Restaurar copia'),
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
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Versión v${ReleaseUpdateChecker.currentAppVersion} · GitHub Releases (${ReleaseUpdateChecker.repoSlug})',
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

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate.toLocal(),
      firstDate: DateTime(1920),
      lastDate: DateTime(now.year - 8, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = DateTime.utc(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _openThemePicker(AppThemePreset current) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (ctx) {
        final darkPresets = AppThemePreset.values
            .where((p) => p.isDark)
            .toList();
        final lightPresets = AppThemePreset.values
            .where((p) => !p.isDark)
            .toList();

        Widget buildTile(AppThemePreset preset) {
          final selected = preset == current;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            color: selected
                ? Theme.of(ctx).colorScheme.surfaceContainerHighest
                : null,
            child: ListTile(
              leading: _ThemeSwatchPreview(preset: preset),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      preset.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    preset.categoryTag,
                    style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurface
                          .withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
              subtitle: Text(preset.description),
              trailing: selected
                  ? Icon(
                      Icons.check_circle,
                      color: Theme.of(ctx).colorScheme.primary,
                    )
                  : const Icon(Icons.chevron_right),
              onTap: () {
                ref.read(themePresetProvider.notifier).setPreset(preset);
                Navigator.of(ctx).pop();
              },
            ),
          );
        }

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          builder: (_, scrollController) => ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Elige tu tema (8 estilos originales)',
                      style: Theme.of(ctx).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'TEMAS OSCUROS',
                style: Theme.of(ctx).textTheme.labelMedium
                    ?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final p in darkPresets) buildTile(p),
              const SizedBox(height: 12),
              Text(
                'TEMAS CLAROS · EDITORIAL & INDUSTRIAL',
                style: Theme.of(ctx).textTheme.labelMedium
                    ?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final p in lightPresets) buildTile(p),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile(UserProfile current) async {
    setState(() => _busy = true);
    try {
      final weightText = _targetWeightCtrl.text.trim();
      final fatText = _targetFatCtrl.text.trim();
      final updated = current.copyWith(
        name: _nameCtrl.text.trim().isEmpty
            ? current.name
            : _nameCtrl.text.trim(),
        sex: _sex,
        birthDate: _birthDate,
        heightCm: int.tryParse(_heightCtrl.text) ?? current.heightCm,
        targetWeightKg: weightText.isEmpty
            ? null
            : double.tryParse(weightText.replaceAll(',', '.')),
        clearTargetWeight: weightText.isEmpty,
        targetFatPercent: fatText.isEmpty
            ? null
            : double.tryParse(fatText.replaceAll(',', '.')),
        clearTargetFat: fatText.isEmpty,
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
      if (!info.hasUpdate) {
        final msg =
            info.notesSummary ??
            'Ya estás en la última versión (v${info.currentVersion}).';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _ReleaseUpdateDialog(info: info),
      );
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

  Future<void> _restoreBackupDialog() async {
    setState(() => _busy = true);
    try {
      final backups = await ref.read(backupServiceProvider).listBackups();
      if (!mounted) return;
      if (backups.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay copias de seguridad SQLite disponibles.'),
          ),
        );
        return;
      }

      final selectedPath = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restaurar backup SQLite'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Antes de restaurar se creará automáticamente una copia de seguridad (pre_restore) de tu base actual.',
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: backups.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final b = backups[idx];
                      final kb = (b.sizeBytes / 1024).toStringAsFixed(1);
                      final dateStr = DateFormat('dd/MM/yyyy HH:mm')
                          .format(b.createdAt.toLocal());
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.storage_outlined),
                        title: Text(b.fileName),
                        subtitle: Text('$dateStr · $kb KB'),
                        onTap: () => Navigator.of(ctx).pop(b.path),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );

      if (selectedPath == null || !mounted) return;
      final restored = await ref
          .read(backupServiceProvider)
          .restoreBackup(selectedPath);
      ref.invalidate(appDatabaseProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Backup restaurado correctamente: ${restored.fileName}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al restaurar backup: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importExternalFullBackup() async {
    setState(() => _busy = true);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['sqlite', 'db', 'json'],
      );
      if (files.isEmpty || files.first.path == null) return;
      final res = await ref
          .read(fullBackupServiceProvider)
          .importOrRestoreFile(files.first.path!);
      if (res.requiresDatabaseReload) {
        ref.invalidate(appDatabaseProvider);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.summaryMessage)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al importar/restaurar copia: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _ReleaseUpdateDialog extends ConsumerStatefulWidget {
  const _ReleaseUpdateDialog({required this.info});

  final ReleaseUpdateInfo info;

  @override
  ConsumerState<_ReleaseUpdateDialog> createState() =>
      _ReleaseUpdateDialogState();
}

class _ReleaseUpdateDialogState extends ConsumerState<_ReleaseUpdateDialog> {
  bool _working = false;
  UpdateDownloadProgress? _progress;
  File? _downloadedFile;
  String? _statusMessage;
  String? _errorMessage;

  Future<void> _downloadAndInstall() async {
    final asset = widget.info.assetForCurrentPlatform();
    if (asset == null) return;

    setState(() {
      _working = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    final installer = ref.read(releaseUpdateInstallerProvider);
    try {
      var file = _downloadedFile;
      if (file == null || !await file.exists()) {
        file = await installer.downloadAndVerifyAsset(
          asset: asset,
          checksumAsset: widget.info.checksumAsset,
          onProgress: (p) {
            if (mounted) {
              setState(() => _progress = p);
            }
          },
        );
        if (!mounted) return;
        setState(() {
          _downloadedFile = file;
          _progress = UpdateDownloadProgress(
            phase: UpdateInstallPhase.installing,
            receivedBytes: asset.sizeBytes,
            totalBytes: asset.sizeBytes,
          );
        });
      }

      final result = await installer.installDownloadedUpdate(
        file,
        beforeWindowsExit: () async {
          await ref.read(appDatabaseProvider).close();
        },
      );
      if (!mounted) return;
      setState(() {
        _working = false;
        _statusMessage = result.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _working = false;
        _errorMessage = 'Error al actualizar: $e';
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
    final kb = bytes / 1024;
    return '${kb.toStringAsFixed(0)} KB';
  }

  String _phaseLabel(UpdateDownloadProgress p) {
    switch (p.phase) {
      case UpdateInstallPhase.downloading:
        final pct = p.fraction != null
            ? ' (${(p.fraction! * 100).round()}%)'
            : '';
        final total = p.totalBytes > 0
            ? ' / ${_formatBytes(p.totalBytes)}'
            : '';
        return 'Descargando... ${_formatBytes(p.receivedBytes)}$total$pct';
      case UpdateInstallPhase.verifying:
        return 'Verificando integridad SHA-256...';
      case UpdateInstallPhase.installing:
        return 'Iniciando instalador...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final asset = widget.info.assetForCurrentPlatform();
    final hasDownloaded = _downloadedFile != null;

    return AlertDialog(
      title: Text('Nueva versión ${widget.info.latestVersion}'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Actual: v${widget.info.currentVersion} → Disponible: ${widget.info.latestVersion}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (asset != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Paquete: ${asset.name} (${_formatBytes(asset.sizeBytes)})',
                  style: theme.textTheme.bodySmall,
                ),
                if (widget.info.checksumAsset != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Verificación SHA-256 automática (SHA256SUMS.txt)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ] else ...[
                const SizedBox(height: 8),
                Text(
                  'No se encontró un paquete instalable para esta plataforma en el release. '
                  'Puedes descargarlo manualmente desde GitHub Releases.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (widget.info.notesSummary != null &&
                  widget.info.notesSummary!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.info.notesSummary!,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
              if (_working && _progress != null) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(value: _progress!.fraction),
                const SizedBox(height: 6),
                Text(_phaseLabel(_progress!), style: theme.textTheme.bodySmall),
              ] else if (_working) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
                const SizedBox(height: 6),
                Text(
                  'Preparando descarga...',
                  style: theme.textTheme.bodySmall,
                ),
              ],
              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _statusMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _working ? null : () => Navigator.of(context).pop(),
          child: Text(_statusMessage != null ? 'Cerrar' : 'Más tarde'),
        ),
        if (asset != null)
          FilledButton.icon(
            onPressed: _working ? null : _downloadAndInstall,
            icon: Icon(
              hasDownloaded ? Icons.install_mobile : Icons.download_outlined,
            ),
            label: Text(
              hasDownloaded ? 'Instalar ahora' : 'Descargar e instalar',
            ),
          )
        else
          FilledButton.tonalIcon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.info.releaseUrl));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enlace de GitHub Releases copiado.'),
                ),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar enlace'),
          ),
      ],
    );
  }
}

class _ThemeSwatchPreview extends StatelessWidget {
  const _ThemeSwatchPreview({required this.preset});

  final AppThemePreset preset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 36,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: preset.canvas,
        borderRadius: BorderRadius.circular(preset.cardRadius.clamp(4, 10)),
        border: Border.all(color: preset.border, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _dot(preset.surface, preset.border),
          _dot(preset.primary, preset.border),
          _dot(preset.secondary, preset.border),
        ],
      ),
    );
  }

  Widget _dot(Color color, Color border) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border.withValues(alpha: 0.6), width: 0.8),
      ),
    );
  }
}
