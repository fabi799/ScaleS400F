import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/db/database_backup_service.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/models/body_tape_measurement.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late AppDatabase db;
  late MeasurementRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = MeasurementRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'persists, soft-deletes, restores and preserves 50/250 kHz impedances',
    () async {
      final profile = await repo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 20, 8, 30);

      final m = Measurement(
        uuid: 'meas-1',
        userId: profile.uuid,
        measuredAtUtc: now,
        updatedAtUtc: now,
        sourceDeviceId: 'test-device',
        captureSource: CaptureSource.mock,
        evaluationSource: EvaluationSource.scaleNative,
        weightKg: 76.4,
        fatPercent: 17.2,
        impedance50khzOhm: 489.5,
        impedance250khzOhm: 444.7,
        heartRateBpm: 64,
        bodyScore: 84,
        tags: const ['Ayunas', 'Post-entreno'],
      );

      await repo.upsertMeasurement(m);

      var list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list.length, 1);
      expect(list.first.impedance50khzOhm, 489.5);
      expect(list.first.impedance250khzOhm, 444.7);
      expect(list.first.tags, containsAll(['Ayunas', 'Post-entreno']));

      await repo.softDeleteMeasurement('meas-1');
      list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list, isEmpty);

      await repo.restoreMeasurement('meas-1');
      list = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(list.length, 1);
    },
  );

  test(
    'deleteMockHistory removes only mock measurements and sync excludes mock',
    () async {
      final profile = await repo.getOrCreateDefaultProfile();
      final now = DateTime.utc(2026, 12, 21, 9, 0);

      await repo.upsertMeasurement(
        Measurement(
          uuid: 'mock-1',
          userId: profile.uuid,
          measuredAtUtc: now.subtract(const Duration(days: 1)),
          updatedAtUtc: now,
          sourceDeviceId: 'mock',
          captureSource: CaptureSource.mock,
          evaluationSource: EvaluationSource.formulaFallback,
          weightKg: 75.0,
          tags: const ['Ayunas'],
        ),
      );
      await repo.upsertMeasurement(
        Measurement(
          uuid: 'real-ble-1',
          userId: profile.uuid,
          measuredAtUtc: now,
          updatedAtUtc: now,
          sourceDeviceId: 'android-ble',
          captureSource: CaptureSource.bleGattLive,
          evaluationSource: EvaluationSource.formulaFallback,
          weightKg: 76.2,
          tags: const ['Ayunas'],
        ),
      );

      final syncList = await repo.getAllMeasurementsForSync();
      expect(syncList.map((m) => m.uuid).toList(), ['real-ble-1']);

      final removed = await repo.deleteMockHistory(profile.uuid);
      expect(removed, 1);

      final remaining = await repo.watchActiveMeasurements(profile.uuid).first;
      expect(remaining.map((m) => m.uuid).toList(), ['real-ble-1']);
    },
  );

  test(
    'A-04: persists and reads key-value preferences in app_settings',
    () async {
      expect(await repo.getSetting('simulator_enabled'), isNull);
      await repo.setSetting('simulator_enabled', 'true');
      expect(await repo.getSetting('simulator_enabled'), 'true');
      await repo.setSetting('simulator_enabled', 'false');
      expect(await repo.getSetting('simulator_enabled'), 'false');
      await repo.deleteSetting('simulator_enabled');
      expect(await repo.getSetting('simulator_enabled'), isNull);
    },
  );

  test(
    'A-06: DatabaseBackupService creates, validates and restores SQLite backup',
    () async {
      final tmpDir = await Directory.systemTemp.createTemp(
        'scales400_bk_test_',
      );
      final dbFile = File(p.join(tmpDir.path, 'active.sqlite'));
      final bkDir = Directory(p.join(tmpDir.path, 'backups'));
      final fileDb = AppDatabase.forTesting(NativeDatabase(dbFile));
      final fileRepo = MeasurementRepository(fileDb);
      final backupSvc = DatabaseBackupService(
        fileDb,
        backupDirectoryResolver: () async => bkDir,
        databaseFileResolver: () async => dbFile,
      );

      try {
        final profile = await fileRepo.getOrCreateDefaultProfile();
        await fileRepo.setSetting('health_auto_sync_enabled', 'true');
        final created = await backupSvc.createBackup(reason: 'test');
        expect(
          await DatabaseBackupService.isValidSqliteFile(created.path),
          isTrue,
        );

        // Modificar estado actual después del backup
        await fileRepo.setSetting('health_auto_sync_enabled', 'false');

        // Archivo corrupto debe rechazarse con FormatException
        final corrupt = File(p.join(tmpDir.path, 'corrupt.sqlite'));
        await corrupt.writeAsString('not-a-sqlite-file');
        await expectLater(
          backupSvc.restoreBackup(corrupt.path, createSafetyBackup: false),
          throwsA(isA<FormatException>()),
        );

        // Restaurar backup válido (cierra fileDb)
        await backupSvc.restoreBackup(created.path, createSafetyBackup: true);

        // Reabrir BD restaurada y verificar que volvió a 'true'
        final reopenedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
        try {
          final reopenedRepo = MeasurementRepository(reopenedDb);
          expect(
            await reopenedRepo.getSetting('health_auto_sync_enabled'),
            'true',
          );
          final restoredProfile = await reopenedRepo
              .watchPrimaryProfile()
              .first;
          expect(restoredProfile?.uuid, profile.uuid);
        } finally {
          await reopenedDb.close();
        }
      } finally {
        if (tmpDir.existsSync()) {
          await tmpDir.delete(recursive: true);
        }
      }
    },
  );

  test(
    'v1.0.6: CRUD and soft-delete/restore for body_tape_measurements',
    () async {
      final profile = await repo.getOrCreateDefaultProfile();
      final t1 = DateTime.utc(2026, 12, 14, 9, 0);
      final t2 = DateTime.utc(2026, 12, 21, 9, 0);

      await repo.upsertBodyTapeMeasurement(
        BodyTapeMeasurement(
          uuid: 'tape-1',
          userId: profile.uuid,
          measuredAtUtc: t1,
          updatedAtUtc: t1,
          chestCm: 99.0,
          waistCm: 84.5,
          hipsCm: 97.0,
          thighCm: 56.5,
          note: 'Semana 1',
        ),
      );
      await repo.upsertBodyTapeMeasurement(
        BodyTapeMeasurement(
          uuid: 'tape-2',
          userId: profile.uuid,
          measuredAtUtc: t2,
          updatedAtUtc: t2,
          chestCm: 99.5,
          waistCm: 83.0,
          hipsCm: 96.5,
          thighCm: 57.0,
        ),
      );

      var active = await repo
          .watchActiveBodyTapeMeasurements(profile.uuid)
          .first;
      expect(active.length, 2);
      expect(active.first.uuid, 'tape-2');
      expect(active.first.waistCm, 83.0);

      await repo.softDeleteBodyTapeMeasurement('tape-2');
      active = await repo.watchActiveBodyTapeMeasurements(profile.uuid).first;
      expect(active.length, 1);
      expect(active.first.uuid, 'tape-1');

      // Sync sigue viendo el tombstone para propagarlo
      final forSync = await repo.getAllBodyTapeForSync();
      expect(forSync.length, 2);
      expect(forSync.where((e) => e.uuid == 'tape-2').first.isDeleted, isTrue);

      await repo.restoreBodyTapeMeasurement('tape-2');
      active = await repo.watchActiveBodyTapeMeasurements(profile.uuid).first;
      expect(active.length, 2);
    },
  );

  test('v1.0.6: migrates SQLite schema v2 to v3 creating body_tape_measurements without data loss', () async {
    final tmpDir = await Directory.systemTemp.createTemp('s400_mig_v3_');
    final dbFile = File(p.join(tmpDir.path, 'mig.sqlite'));
    try {
      // Simular una BD v2 existente (con perfil + setting, sin body_tape_measurements)
      final seedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
      final seedRepo = MeasurementRepository(seedDb);
      final profile = await seedRepo.getOrCreateDefaultProfile();
      await seedRepo.setSetting('simulator_enabled', 'false');
      await seedDb.customStatement('DROP TABLE body_tape_measurements');
      await seedDb.customStatement('PRAGMA user_version = 2');
      await seedDb.close();

      // Reabrir con AppDatabase (schemaVersion = 3) para disparar onUpgrade(2 -> 3)
      final upgradedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
      try {
        final upgradedRepo = MeasurementRepository(upgradedDb);
        expect(await upgradedRepo.getSetting('simulator_enabled'), 'false');
        final loadedProfile = await upgradedRepo.watchPrimaryProfile().first;
        expect(loadedProfile?.uuid, profile.uuid);

        final now = DateTime.utc(2026, 12, 21, 10, 0);
        await upgradedRepo.upsertBodyTapeMeasurement(
          BodyTapeMeasurement(
            uuid: 'tape-after-mig',
            userId: profile.uuid,
            measuredAtUtc: now,
            updatedAtUtc: now,
            waistCm: 82.0,
          ),
        );
        final list = await upgradedRepo
            .watchActiveBodyTapeMeasurements(profile.uuid)
            .first;
        expect(list.length, 1);
        expect(list.first.waistCm, 82.0);
      } finally {
        await upgradedDb.close();
      }
    } finally {
      if (tmpDir.existsSync()) {
        await tmpDir.delete(recursive: true);
      }
    }
  });
}
