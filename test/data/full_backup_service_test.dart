import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/db/database_backup_service.dart';
import 'package:scale_s400_local/data/export/full_backup_service.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/models/body_tape_measurement.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('exports and imports full JSON backup (profiles, weigh-ins, tags, body tape, settings) without duplicates or secrets', () async {
    final tmpDir = await Directory.systemTemp.createTemp('s400_full_json_');
    final srcDbFile = File(p.join(tmpDir.path, 'src.sqlite'));
    final dstDbFile = File(p.join(tmpDir.path, 'dst.sqlite'));
    final backupsDir = Directory(p.join(tmpDir.path, 'backups'));
    final exportsDir = Directory(p.join(tmpDir.path, 'exports'));

    final srcDb = AppDatabase.forTesting(NativeDatabase(srcDbFile));
    final dstDb = AppDatabase.forTesting(NativeDatabase(dstDbFile));
    try {
      final srcRepo = MeasurementRepository(srcDb);
      final profile = await srcRepo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 21, 8, 0);

      await srcRepo.upsertProfile(
        profile.copyWith(name: 'Fabián', updatedAtUtc: now),
      );
      await srcRepo.upsertMeasurement(
        Measurement(
          uuid: 'm-full-1',
          userId: profile.uuid,
          measuredAtUtc: now,
          updatedAtUtc: now,
          sourceDeviceId: 'pc-win',
          captureSource: CaptureSource.bleGattOffline,
          evaluationSource: EvaluationSource.scaleNative,
          weightKg: 75.4,
          fatPercent: 16.5,
          impedance50khzOhm: 482.0,
          impedance250khzOhm: 438.0,
          tags: const ['Ayunas'],
        ),
      );
      await srcRepo.upsertBodyTapeMeasurement(
        BodyTapeMeasurement(
          uuid: 'tape-full-1',
          userId: profile.uuid,
          measuredAtUtc: now,
          updatedAtUtc: now,
          chestCm: 98.5,
          waistCm: 82.0,
          hipsCm: 95.5,
          thighCm: 56.0,
          note: 'Control semanal',
        ),
      );
      await srcRepo.setSetting('simulator_enabled', 'false');

      final srcBackupSvc = DatabaseBackupService(
        srcDb,
        backupDirectoryResolver: () async => backupsDir,
        databaseFileResolver: () async => srcDbFile,
      );
      final srcFullSvc = FullBackupService(
        database: srcDb,
        repository: srcRepo,
        backupService: srcBackupSvc,
        exportDirectoryResolver: () async => exportsDir,
      );

      final exported = await srcFullSvc.exportJsonBackup();
      expect(File(exported.path).existsSync(), isTrue);

      final rawJson = jsonDecode(
        await File(exported.path).readAsString(),
      ) as Map<String, dynamic>;
      expect(rawJson['format'], FullBackupService.jsonBackupFormat);
      expect(rawJson['includes_secrets'], isFalse);
      expect(rawJson.containsKey('ble_key'), isFalse);
      expect(rawJson.containsKey('login_token'), isFalse);

      // Importar en BD destino nueva
      final dstRepo = MeasurementRepository(dstDb);
      final dstBackupSvc = DatabaseBackupService(
        dstDb,
        backupDirectoryResolver: () async => backupsDir,
        databaseFileResolver: () async => dstDbFile,
      );
      final dstFullSvc = FullBackupService(
        database: dstDb,
        repository: dstRepo,
        backupService: dstBackupSvc,
        exportDirectoryResolver: () async => exportsDir,
      );

      final firstImport = await dstFullSvc.importOrRestoreFile(exported.path);
      expect(firstImport.format, 'json');
      expect(firstImport.requiresDatabaseReload, isFalse);
      expect(firstImport.measurementsMerged, 1);
      expect(firstImport.bodyTapeMerged, 1);

      // Verificar backup previo automático creado
      final createdBackups = await dstBackupSvc.listBackups();
      expect(
        createdBackups.any((b) => b.fileName.contains('pre_full_import')),
        isTrue,
      );

      // Verificar datos restaurados
      final dstProfile = await dstRepo.watchPrimaryProfile().first;
      expect(dstProfile?.name, 'Fabián');
      final dstMeas = await dstRepo
          .watchActiveMeasurements(dstProfile!.uuid)
          .first;
      expect(dstMeas.length, 1);
      expect(dstMeas.first.tags, ['Ayunas']);
      final dstTape = await dstRepo
          .watchActiveBodyTapeMeasurements(dstProfile.uuid)
          .first;
      expect(dstTape.length, 1);
      expect(dstTape.first.waistCm, 82.0);
      expect(await dstRepo.getSetting('simulator_enabled'), 'false');

      // Re-importar el mismo JSON no debe duplicar registros
      final secondImport = await dstFullSvc.importOrRestoreFile(exported.path);
      expect(secondImport.measurementsMerged, 0);
      expect(secondImport.bodyTapeMerged, 0);
      expect(
        (await dstRepo.watchActiveMeasurements(dstProfile.uuid).first).length,
        1,
      );
      expect(
        (await dstRepo.watchActiveBodyTapeMeasurements(dstProfile.uuid).first)
            .length,
        1,
      );
    } finally {
      await srcDb.close();
      await dstDb.close();
      if (tmpDir.existsSync()) {
        await tmpDir.delete(recursive: true);
      }
    }
  });

  test('exports full SQLite backup and restores it cleanly including body tape measurements', () async {
    final tmpDir = await Directory.systemTemp.createTemp('s400_full_sql_');
    final activeDbFile = File(p.join(tmpDir.path, 'active.sqlite'));
    final backupsDir = Directory(p.join(tmpDir.path, 'backups'));
    final exportsDir = Directory(p.join(tmpDir.path, 'exports'));

    final activeDb = AppDatabase.forTesting(NativeDatabase(activeDbFile));
    try {
      final repo = MeasurementRepository(activeDb);
      final profile = await repo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 21, 9, 0);
      await repo.upsertBodyTapeMeasurement(
        BodyTapeMeasurement(
          uuid: 'tape-sql-1',
          userId: profile.uuid,
          measuredAtUtc: now,
          updatedAtUtc: now,
          waistCm: 81.5,
          hipsCm: 94.0,
        ),
      );

      final backupSvc = DatabaseBackupService(
        activeDb,
        backupDirectoryResolver: () async => backupsDir,
        databaseFileResolver: () async => activeDbFile,
      );
      final fullSvc = FullBackupService(
        database: activeDb,
        repository: repo,
        backupService: backupSvc,
        exportDirectoryResolver: () async => exportsDir,
      );

      final exported = await fullSvc.exportSqliteBackup();
      expect(
        await DatabaseBackupService.isValidSqliteFile(exported.path),
        isTrue,
      );

      // Borrar registro tras exportar
      await repo.softDeleteBodyTapeMeasurement('tape-sql-1');
      expect(
        await repo.watchActiveBodyTapeMeasurements(profile.uuid).first,
        isEmpty,
      );

      // Restaurar la copia SQLite (cierra activeDb)
      final restored = await fullSvc.importOrRestoreFile(exported.path);
      expect(restored.format, 'sqlite');
      expect(restored.requiresDatabaseReload, isTrue);

      // Reabrir y verificar que tape-sql-1 ha vuelto
      final reopened = AppDatabase.forTesting(NativeDatabase(activeDbFile));
      try {
        final reopenedRepo = MeasurementRepository(reopened);
        final list = await reopenedRepo
            .watchActiveBodyTapeMeasurements(profile.uuid)
            .first;
        expect(list.length, 1);
        expect(list.first.waistCm, 81.5);
      } finally {
        await reopened.close();
      }
    } finally {
      if (tmpDir.existsSync()) {
        await tmpDir.delete(recursive: true);
      }
    }
  });
}
