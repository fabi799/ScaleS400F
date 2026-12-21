import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/importers/history_importer.dart';
import '../../domain/importers/universal_spreadsheet_importer.dart';
import '../../domain/importers/xiaomi_export_importer.dart';
import '../../domain/models/user_profile.dart';
import '../../platform/platform_registry.dart';
import '../shared/providers.dart';

/// Pantalla de Importación de históricos (Xiaomi / CSV / XLSX / Health Connect)
/// y Exportación en 1 clic a Excel (`.xlsx`) y `.csv`.
class ImportExportScreen extends ConsumerStatefulWidget {
  const ImportExportScreen({super.key});

  @override
  ConsumerState<ImportExportScreen> createState() => _ImportExportScreenState();
}

class _ImportExportScreenState extends ConsumerState<ImportExportScreen> {
  ImportPreview? _preview;
  bool _busy = false;
  String? _statusMsg;
  String? _lastExportedPath;

  Future<void> _exportFullSqlite() async {
    setState(() {
      _busy = true;
      _lastExportedPath = null;
    });
    try {
      final res = await ref
          .read(fullBackupServiceProvider)
          .exportSqliteBackup();
      if (!mounted) return;
      setState(() {
        _lastExportedPath = res.path;
        _statusMsg =
            'Copia completa SQLite guardada (${(res.sizeBytes / 1024).toStringAsFixed(1)} KB):\n${res.path}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error al exportar copia SQLite: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportFullJson() async {
    setState(() {
      _busy = true;
      _lastExportedPath = null;
    });
    try {
      final res = await ref.read(fullBackupServiceProvider).exportJsonBackup();
      if (!mounted) return;
      setState(() {
        _lastExportedPath = res.path;
        _statusMsg =
            'Copia completa JSON guardada (${(res.sizeBytes / 1024).toStringAsFixed(1)} KB):\n${res.path}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error al exportar copia JSON: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importOrRestoreFullBackup() async {
    setState(() {
      _busy = true;
      _preview = null;
      _lastExportedPath = null;
    });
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
      setState(() => _statusMsg = res.summaryMessage);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error al importar/restaurar copia: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportXlsx() async {
    final measurements = ref.read(measurementsStreamProvider).value ?? const [];
    if (measurements.isEmpty) return;
    setState(() => _busy = true);
    try {
      final path = await ref
          .read(dataExporterProvider)
          .saveXlsxToDocuments(measurements);
      if (!mounted) return;
      setState(() {
        _lastExportedPath = path;
        _statusMsg = 'Excel (.xlsx) exportado en:\n$path';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error al exportar Excel: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportCsv() async {
    final measurements = ref.read(measurementsStreamProvider).value ?? const [];
    if (measurements.isEmpty) return;
    setState(() => _busy = true);
    try {
      final path = await ref
          .read(dataExporterProvider)
          .saveCsvToDocuments(measurements);
      if (!mounted) return;
      setState(() {
        _lastExportedPath = path;
        _statusMsg = 'CSV exportado en:\n$path';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error al exportar CSV: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportTemplate() async {
    setState(() => _busy = true);
    try {
      final csv = UniversalSpreadsheetImporter.generateTemplateCsv();
      final path = await ref
          .read(dataExporterProvider)
          .saveToDocuments(
            fileName: 'scales400_plantilla.csv',
            bytes: utf8.encode(csv),
          );
      if (!mounted) return;
      setState(() => _statusMsg = 'Plantilla CSV guardada en:\n$path');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndPreview({
    required HistoryImporter importer,
    required List<String> extensions,
    required UserProfile profile,
  }) async {
    setState(() {
      _busy = true;
      _preview = null;
      _statusMsg = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
      );
      if (files.isEmpty) return;

      final file = files.first;
      final path = file.path;
      if (path == null) return;
      final bytes = await File(path).readAsBytes();

      final parsed = importer.parseBytes(
        bytes: bytes,
        fileName: file.name,
        profile: profile,
      );
      final preview = await ref
          .read(importOrchestratorProvider)
          .buildPreview(userId: profile.uuid, parsed: parsed);
      if (!mounted) return;
      setState(() => _preview = preview);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error leyendo archivo: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importFromHealthConnect(UserProfile profile) async {
    setState(() {
      _busy = true;
      _preview = null;
      _statusMsg = null;
    });
    try {
      final gw = ref.read(externalHealthGatewayProvider);
      final granted = await gw.requestPermissions();
      if (!granted) {
        setState(
          () => _statusMsg = 'Permisos de Health Connect no concedidos.',
        );
        return;
      }
      final items = await gw.readHistoricalMeasurements(profile: profile);
      final parsed = ParsedImportBatch(
        sourceLabel: 'Android Health Connect (lectura puntual)',
        headers: const ['date', 'weight', 'fat'],
        measurements: items,
        errors: const [],
      );
      final preview = await ref
          .read(importOrchestratorProvider)
          .buildPreview(userId: profile.uuid, parsed: parsed);
      if (!mounted) return;
      setState(() => _preview = preview);
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error leyendo Health Connect: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmImport() async {
    final preview = _preview;
    if (preview == null || preview.newItems.isEmpty) return;
    setState(() => _busy = true);
    try {
      final count = await ref
          .read(importOrchestratorProvider)
          .commitImport(preview);
      if (!mounted) return;
      setState(() {
        _preview = null;
        _statusMsg =
            'Importación completada: $count mediciones añadidas tras backup automático de SQLite '
            '(sin re-subir masivamente a Health Connect).';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Importación cancelada: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(activeProfileProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Importar y Exportar Datos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_statusMsg != null) ...[
                  Card(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_statusMsg!),
                          if (_lastExportedPath != null &&
                              PlatformRegistry.isWindowsDesktop) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => ref
                                  .read(fullBackupServiceProvider)
                                  .openContainingFolder(_lastExportedPath!),
                              icon: const Icon(Icons.folder_open_outlined),
                              label: const Text('Abrir carpeta'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Copia completa de todos los datos',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Exporta o restaura perfiles, pesajes, etiquetas, medidas corporales y ajustes no sensibles (.sqlite o .json). '
                          'Por seguridad, no incluye claves BLE ni secretos de LAN Sync. Siempre se crea un backup previo automático antes de importar.',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _busy ? null : _exportFullSqlite,
                              icon: const Icon(Icons.storage_outlined),
                              label: const Text('Exportar todo (.sqlite)'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _busy ? null : _exportFullJson,
                              icon: const Icon(Icons.data_object_outlined),
                              label: const Text('Exportar todo (.json)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _busy
                                  ? null
                                  : _importOrRestoreFullBackup,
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
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exportar histórico (1 clic)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Genera un libro Excel (.xlsx) con pestaña de Mediciones y Resumen Mensual, o un CSV UTF-8.',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _busy ? null : _exportXlsx,
                              icon: const Icon(Icons.table_view_outlined),
                              label: const Text('Exportar Excel (.xlsx)'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _busy ? null : _exportCsv,
                              icon: const Icon(Icons.description_outlined),
                              label: const Text('Exportar .csv'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _exportTemplate,
                              icon: const Icon(Icons.download_outlined),
                              label: const Text('Descargar plantilla .csv'),
                            ),
                          ],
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
                          'Importar históricos antiguos',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Antes de guardar se crea automáticamente un backup de SQLite, se deduplica por fecha/peso y NO se re-sube masivamente a Health Connect.',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _busy || profile == null
                                  ? null
                                  : () => _pickAndPreview(
                                      importer: const XiaomiExportImporter(),
                                      extensions: const ['csv', 'json'],
                                      profile: profile,
                                    ),
                              icon: const Icon(Icons.file_upload_outlined),
                              label: const Text(
                                'Xiaomi Smart Home (.csv / .json)',
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _busy || profile == null
                                  ? null
                                  : () => _pickAndPreview(
                                      importer:
                                          const UniversalSpreadsheetImporter(),
                                      extensions: const ['csv', 'xlsx'],
                                      profile: profile,
                                    ),
                              icon: const Icon(Icons.grid_on_outlined),
                              label: const Text('Universal (.csv / .xlsx)'),
                            ),
                            if (PlatformRegistry.isAndroid)
                              OutlinedButton.icon(
                                onPressed: _busy || profile == null
                                    ? null
                                    : () => _importFromHealthConnect(profile),
                                icon: const Icon(Icons.favorite_border),
                                label: const Text(
                                  'Leer Health Connect (puntual)',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_preview != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resumen previo · ${_preview!.sourceLabel}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  '${_preview!.newItems.length} nuevos',
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${_preview!.duplicatesSkipped} duplicados omitidos',
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${_preview!.errors.length} errores',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              FilledButton.icon(
                                onPressed: _busy || _preview!.newItems.isEmpty
                                    ? null
                                    : _confirmImport,
                                icon: const Icon(Icons.check),
                                label: const Text(
                                  'Crear backup e importar ahora',
                                ),
                              ),
                              const SizedBox(width: 10),
                              TextButton(
                                onPressed: () =>
                                    setState(() => _preview = null),
                                child: const Text('Cancelar'),
                              ),
                            ],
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
      ),
    );
  }
}
