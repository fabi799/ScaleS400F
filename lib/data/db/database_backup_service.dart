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
  });

  final AppDatabase _db;
  final int maxBackups;
  final Future<Directory> Function()? backupDirectoryResolver;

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
    final fileName = 'scales400_${stamp}_$safeReason.sqlite';
    final filePath = p.join(dir.path, fileName);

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
