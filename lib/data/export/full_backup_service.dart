import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/sync/deterministic_merge_engine.dart';
import '../../domain/sync/sync_models.dart';
import '../db/app_database.dart';
import '../db/database_backup_service.dart';
import '../repositories/measurement_repository.dart';

class FullExportResult {
  const FullExportResult({
    required this.path,
    required this.format,
    required this.sizeBytes,
  });

  final String path;
  final String format;
  final int sizeBytes;
}

class FullImportResult {
  const FullImportResult({
    required this.format,
    required this.requiresDatabaseReload,
    required this.summaryMessage,
    this.profilesMerged = 0,
    this.measurementsMerged = 0,
    this.bodyTapeMerged = 0,
    this.settingsRestored = 0,
  });

  final String format;
  final bool requiresDatabaseReload;
  final String summaryMessage;
  final int profilesMerged;
  final int measurementsMerged;
  final int bodyTapeMerged;
  final int settingsRestored;
}

/// Exportación e importación/restauración completa de datos locales de ScaleS400F
/// (perfiles, pesajes, etiquetas, medidas corporales y ajustes no sensibles).
///
/// Nunca lee ni exporta secretos de `flutter_secure_storage` (claves BLE, MACs,
/// tokens ni claves PSK de LAN Sync).
class FullBackupService {
  FullBackupService({
    required AppDatabase database,
    required MeasurementRepository repository,
    required this.backupService,
    DeterministicMergeEngine? mergeEngine,
    this.exportDirectoryResolver,
  }) : _db = database,
       _repo = repository,
       _mergeEngine = mergeEngine ?? const DeterministicMergeEngine();

  static const String jsonBackupFormat = 'scales400_full_backup';

  final AppDatabase _db;
  final MeasurementRepository _repo;
  final DatabaseBackupService backupService;
  final DeterministicMergeEngine _mergeEngine;
  final Future<Directory> Function()? exportDirectoryResolver;

  Future<Directory> _resolveExportDir() async {
    if (exportDirectoryResolver != null) {
      final dir = await exportDirectoryResolver!();
      if (!dir.existsSync()) dir.createSync(recursive: true);
      return dir;
    }
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'ScaleS400F_Exports'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  /// Exporta una copia SQLite consistente 1:1 mediante `VACUUM INTO`.
  Future<FullExportResult> exportSqliteBackup({String? customPath}) async {
    final targetPath = await _resolveTargetPath(
      extension: 'sqlite',
      customPath: customPath,
    );
    final file = File(targetPath);
    if (file.existsSync()) {
      await file.delete();
    }
    await _db.vacuumIntoFile(targetPath);
    final stat = await file.stat();
    return FullExportResult(
      path: file.path,
      format: 'sqlite',
      sizeBytes: stat.size,
    );
  }

  /// Construye un snapshot JSON completo (sin credenciales ni secretos).
  Future<Map<String, dynamic>> buildJsonSnapshot() async {
    final now = DateTime.now().toUtc();
    final profiles = await _repo.getAllProfilesForSync();
    final measurements = await _repo.getAllMeasurementsForSync();
    final bodyTape = await _repo.getAllBodyTapeForSync();
    final settings = await _repo.getAllSettings();

    final bundle = SyncBundle(
      schemaVersion: 2,
      deviceId: 'full-backup-export',
      generatedAtUtc: now,
      profiles: profiles,
      measurements: measurements,
      bodyTapeMeasurements: bodyTape,
    );
    final bundleMap = bundle.toJson();

    return {
      'format': jsonBackupFormat,
      'schema_version': 1,
      'exported_at_utc': now.toIso8601String(),
      'includes_secrets': false,
      'profiles': bundleMap['profiles'],
      'measurements': bundleMap['measurements'],
      'body_tape_measurements': bundleMap['body_tape_measurements'],
      'app_settings': settings,
    };
  }

  /// Exporta la copia completa portable en formato `.json`.
  Future<FullExportResult> exportJsonBackup({String? customPath}) async {
    final targetPath = await _resolveTargetPath(
      extension: 'json',
      customPath: customPath,
    );
    final snapshot = await buildJsonSnapshot();
    final encoded = const JsonEncoder.withIndent('  ').convert(snapshot);
    final file = File(targetPath);
    await file.writeAsBytes(utf8.encode(encoded), flush: true);
    final stat = await file.stat();
    return FullExportResult(
      path: file.path,
      format: 'json',
      sizeBytes: stat.size,
    );
  }

  /// Importa o restaura una copia completa (`.sqlite`/`.db` o `.json`).
  /// Siempre crea un backup de seguridad automático antes de modificar la BD.
  Future<FullImportResult> importOrRestoreFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Archivo de copia no encontrado.', filePath);
    }

    final ext = p.extension(filePath).toLowerCase();
    if (ext == '.sqlite' || ext == '.db') {
      final restored = await backupService.restoreBackup(
        filePath,
        createSafetyBackup: true,
      );
      return FullImportResult(
        format: 'sqlite',
        requiresDatabaseReload: true,
        summaryMessage:
            'Copia SQLite restaurada correctamente (${restored.fileName}). '
            'Se creó un backup de seguridad previo.',
      );
    }

    if (ext == '.json') {
      return _importJsonBackup(file);
    }

    // Fallback por contenido si la extensión no es estándar
    if (await DatabaseBackupService.isValidSqliteFile(filePath)) {
      final restored = await backupService.restoreBackup(
        filePath,
        createSafetyBackup: true,
      );
      return FullImportResult(
        format: 'sqlite',
        requiresDatabaseReload: true,
        summaryMessage:
            'Copia SQLite restaurada correctamente (${restored.fileName}). '
            'Se creó un backup de seguridad previo.',
      );
    }

    throw const FormatException(
      'Formato no soportado. Selecciona un archivo .sqlite, .db o .json de copia completa.',
    );
  }

  Future<FullImportResult> _importJsonBackup(File file) async {
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != jsonBackupFormat) {
      throw const FormatException(
        'El archivo JSON no corresponde a una copia completa de ScaleS400F.',
      );
    }

    final exportedAtStr =
        decoded['exported_at_utc']?.toString() ??
        DateTime.now().toUtc().toIso8601String();
    final bundle = SyncBundle.fromJson({
      'schema_version': decoded['schema_version'] ?? 1,
      'device_id': 'full-backup-import',
      'generated_at_utc': exportedAtStr,
      'profiles': decoded['profiles'] ?? const [],
      'measurements': decoded['measurements'] ?? const [],
      'body_tape_measurements': decoded['body_tape_measurements'] ?? const [],
    });

    // Backup de seguridad obligatorio antes de fusionar datos
    await backupService.createBackup(reason: 'pre_full_import');

    final outcome = await _repo.executeAtomicClientSync(
      remoteBundle: bundle,
      mergeEngine: _mergeEngine,
    );

    var settingsCount = 0;
    final rawSettings = decoded['app_settings'];
    if (rawSettings is Map) {
      for (final entry in rawSettings.entries) {
        final key = entry.key.toString().trim();
        if (key.isEmpty) continue;
        await _repo.setSetting(key, entry.value.toString());
        settingsCount++;
      }
    }

    return FullImportResult(
      format: 'json',
      requiresDatabaseReload: false,
      profilesMerged: outcome.profilesToUpsert.length,
      measurementsMerged: outcome.measurementsToUpsert.length,
      bodyTapeMerged: outcome.bodyTapeToUpsert.length,
      settingsRestored: settingsCount,
      summaryMessage:
          'Copia JSON importada sin duplicados tras backup automático: '
          '${outcome.profilesToUpsert.length} perfiles, '
          '${outcome.measurementsToUpsert.length} pesajes, '
          '${outcome.bodyTapeToUpsert.length} medidas corporales y '
          '$settingsCount ajustes.',
    );
  }

  /// Abre la carpeta que contiene [filePath] en el explorador del sistema.
  Future<bool> openContainingFolder(String filePath) async {
    try {
      if (Platform.isWindows) {
        await Process.start('explorer.exe', [
          '/select,$filePath',
        ], mode: ProcessStartMode.detached);
        return true;
      }
      if (Platform.isMacOS) {
        await Process.start('open', [
          '-R',
          filePath,
        ], mode: ProcessStartMode.detached);
        return true;
      }
      if (Platform.isLinux) {
        await Process.start('xdg-open', [
          File(filePath).parent.path,
        ], mode: ProcessStartMode.detached);
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<String> _resolveTargetPath({
    required String extension,
    String? customPath,
  }) async {
    if (customPath != null && customPath.isNotEmpty) {
      final parent = File(customPath).parent;
      if (!parent.existsSync()) parent.createSync(recursive: true);
      return customPath;
    }
    final dir = await _resolveExportDir();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    return p.join(dir.path, 'scales400_full_backup_$stamp.$extension');
  }
}
