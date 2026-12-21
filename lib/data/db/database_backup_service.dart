import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

class BackupInfo {
  const BackupInfo({
    required this.path,
    required this.fileName,
    required this.createdAt,
    required this.sizeBytes,
  });

  final String path;
  final String fileName;
  final DateTime createdAt;
  final int sizeBytes;
}

/// Backups locales rotativos (5-7 copias) en SQLite antes de migraciones o
/// importaciones masivas (ADR-002).
class DatabaseBackupService {
  DatabaseBackupService(
    this._db, {
    this.maxBackups = 6,
    this.backupDirectoryResolver,
    this.databaseFileResolver,
  });

  static const List<int> _sqliteMagicHeader = [
    0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20, 0x66, // "SQLite f"
    0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, 0x00, // "ormat 3\0"
  ];

  final AppDatabase _db;
  final int maxBackups;
  final Future<Directory> Function()? backupDirectoryResolver;
  final Future<File> Function()? databaseFileResolver;

  Future<File> _resolveActiveDatabaseFile() async {
    if (databaseFileResolver != null) {
      return databaseFileResolver!();
    }
    final appDir = await getApplicationSupportDirectory();
    return File(p.join(appDir.path, 'scale_s400_local.sqlite'));
  }

  static Future<bool> isValidSqliteFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) return false;
    final length = await file.length();
    if (length < _sqliteMagicHeader.length) return false;
    final raf = await file.open();
    try {
      final header = await raf.read(_sqliteMagicHeader.length);
      if (header.length != _sqliteMagicHeader.length) return false;
      for (var i = 0; i < _sqliteMagicHeader.length; i++) {
        if (header[i] != _sqliteMagicHeader[i]) return false;
      }
      return true;
    } finally {
      await raf.close();
    }
  }

  Future<Directory> _resolveDir() async {
    if (backupDirectoryResolver != null) {
      final dir = await backupDirectoryResolver!();
      if (!dir.existsSync()) dir.createSync(recursive: true);
      return dir;
    }
    final appDir = await getApplicationSupportDirectory();
    final dir = Directory(p.join(appDir.path, 'backups'));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  Future<BackupInfo> createBackup({String reason = 'manual'}) async {
    final dir = await _resolveDir();
    final now = DateTime.now().toUtc();
    final stamp =
        '${now.year}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}${_two(now.second)}';
    final safeReason = reason.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    var fileName = 'scales400_${stamp}_$safeReason.sqlite';
    var filePath = p.join(dir.path, fileName);
    var suffix = 1;
    while (File(filePath).existsSync()) {
      fileName = 'scales400_${stamp}_${safeReason}_$suffix.sqlite';
      filePath = p.join(dir.path, fileName);
      suffix++;
    }

    await _db.vacuumIntoFile(filePath);
    await _rotateBackups(dir);

    final file = File(filePath);
    final stat = await file.stat();
    return BackupInfo(
      path: filePath,
      fileName: fileName,
      createdAt: stat.modified,
      sizeBytes: stat.size,
    );
  }

  Future<List<BackupInfo>> listBackups() async {
    final dir = await _resolveDir();
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.sqlite'))
        .toList();

    final infos = <BackupInfo>[];
    for (final f in files) {
      final stat = await f.stat();
      infos.add(
        BackupInfo(
          path: f.path,
          fileName: p.basename(f.path),
          createdAt: stat.modified,
          sizeBytes: stat.size,
        ),
      );
    }
    infos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return infos;
  }

  /// Restaura una copia de seguridad SQLite tras validar su cabecera,
  /// crear un backup de seguridad `pre_restore`, cerrar la BD activa y
  /// limpiar archivos `-wal` / `-shm` obsoletos.
  Future<BackupInfo> restoreBackup(
    String backupPath, {
    bool createSafetyBackup = true,
  }) async {
    final source = File(backupPath);
    if (!source.existsSync()) {
      throw FileSystemException('Backup no encontrado.', backupPath);
    }
    if (!await isValidSqliteFile(backupPath)) {
      throw const FormatException(
        'El archivo seleccionado no es una base de datos SQLite válida.',
      );
    }

    if (createSafetyBackup) {
      await createBackup(reason: 'pre_restore');
    }

    final targetFile = await _resolveActiveDatabaseFile();
    await _db.close();

    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('${targetFile.path}$suffix');
      if (sidecar.existsSync()) {
        try {
          await sidecar.delete();
        } catch (_) {}
      }
    }

    if (!targetFile.parent.existsSync()) {
      targetFile.parent.createSync(recursive: true);
    }
    await source.copy(targetFile.path);

    final stat = await targetFile.stat();
    return BackupInfo(
      path: targetFile.path,
      fileName: p.basename(source.path),
      createdAt: stat.modified,
      sizeBytes: stat.size,
    );
  }

  Future<void> _rotateBackups(Directory dir) async {
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.sqlite'))
        .toList();
    files.sort(
      (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
    );
    if (files.length <= maxBackups) return;
    for (final obsolete in files.sublist(maxBackups)) {
      try {
        await obsolete.delete();
      } catch (_) {
        // Ignorar si el archivo está temporalmente bloqueado
      }
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
