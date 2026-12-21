import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  TextColumn get uuid => text()();
  TextColumn get name => text()();
  TextColumn get sex => text()();
  DateTimeColumn get birthDate => dateTime()();
  IntColumn get heightCm => integer()();
  IntColumn get scaleProfileSlot => integer().nullable()();
  RealColumn get targetWeightKg => real().nullable()();
  RealColumn get targetFatPercent => real().nullable()();
  BoolColumn get isGuest => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAtUtc => dateTime()();
  DateTimeColumn get deletedAtUtc => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uuid};
}

@DataClassName('MeasurementRow')
@TableIndex(
  name: 'idx_measurements_user_date',
  columns: {#userId, #measuredAtUtc},
)
@TableIndex(name: 'idx_measurements_updated', columns: {#updatedAtUtc})
@TableIndex(name: 'idx_measurements_deleted', columns: {#deletedAtUtc})
class Measurements extends Table {
  TextColumn get uuid => text()();
  TextColumn get userId => text().references(UserProfiles, #uuid)();
  DateTimeColumn get measuredAtUtc => dateTime()();
  DateTimeColumn get updatedAtUtc => dateTime()();
  DateTimeColumn get deletedAtUtc => dateTime().nullable()();
  TextColumn get sourceDeviceId => text()();
  TextColumn get captureSource => text()();
  TextColumn get evaluationSource => text()();

  RealColumn get weightKg => real()();
  RealColumn get bmi => real().nullable()();
  RealColumn get fatPercent => real().nullable()();
  RealColumn get fatMassKg => real().nullable()();
  RealColumn get muscleMassKg => real().nullable()();
  RealColumn get musclePercent => real().nullable()();
  RealColumn get fatFreeMassKg => real().nullable()();
  RealColumn get waterPercent => real().nullable()();
  RealColumn get waterMassKg => real().nullable()();
  RealColumn get boneMassKg => real().nullable()();
  RealColumn get bonePercent => real().nullable()();
  RealColumn get visceralFat => real().nullable()();
  RealColumn get proteinPercent => real().nullable()();
  RealColumn get proteinMassKg => real().nullable()();
  IntColumn get bmrKcalDay => integer().nullable()();
  RealColumn get idealWeightKg => real().nullable()();
  IntColumn get heartRateBpm => integer().nullable()();

  IntColumn get metabolicAgeYears => integer().nullable()();
  IntColumn get bodyTypeCode => integer().nullable()();
  TextColumn get bodyTypeName => text().nullable()();
  IntColumn get bodyScore => integer().nullable()();

  // Nomenclatura estricta ADR-004 (prohibidos impedance_low / impedance_high)
  RealColumn get impedance50khzOhm => real().nullable()();
  RealColumn get impedance250khzOhm => real().nullable()();
  RealColumn get impedanceRatio => real().nullable()();

  BoolColumn get isOutlier => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  IntColumn get frameCounter => integer().nullable()();
  IntColumn get deviceTimestamp => integer().nullable()();
  TextColumn get rawPayload => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uuid};
}

class MeasurementTags extends Table {
  TextColumn get measurementUuid => text().references(Measurements, #uuid)();
  TextColumn get tag => text()();
  DateTimeColumn get updatedAtUtc => dateTime()();
  DateTimeColumn get deletedAtUtc => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {measurementUuid, tag};
}

class SyncPeers extends Table {
  TextColumn get peerDeviceId => text()();
  TextColumn get displayName => text()();
  TextColumn get lastKnownIp => text().nullable()();
  IntColumn get port => integer().withDefault(const Constant(41401))();
  DateTimeColumn get lastSyncCursorUtc => dateTime().nullable()();
  DateTimeColumn get pairedAtUtc => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {peerDeviceId};
}

class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get target => text()();
  TextColumn get entityType => text()();
  TextColumn get entityUuid => text()();
  TextColumn get operation => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAtUtc => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
}

class DiagnosticLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestampUtc => dateTime()();
  TextColumn get category => text()();
  TextColumn get level => text()();
  TextColumn get messageSanitized => text()();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAtUtc => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DataClassName('BodyTapeMeasurementRow')
@TableIndex(name: 'idx_body_tape_user_date', columns: {#userId, #measuredAtUtc})
@TableIndex(name: 'idx_body_tape_updated', columns: {#updatedAtUtc})
class BodyTapeMeasurements extends Table {
  TextColumn get uuid => text()();
  TextColumn get userId => text().references(UserProfiles, #uuid)();
  DateTimeColumn get measuredAtUtc => dateTime()();
  DateTimeColumn get updatedAtUtc => dateTime()();
  DateTimeColumn get deletedAtUtc => dateTime().nullable()();

  RealColumn get chestCm => real().nullable()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get thighCm => real().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {uuid};
}

@DriftDatabase(
  tables: [
    UserProfiles,
    Measurements,
    MeasurementTags,
    SyncPeers,
    SyncOutbox,
    DiagnosticLogs,
    AppSettings,
    BodyTapeMeasurements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(appSettings);
      }
      if (from < 3) {
        await m.createTable(bodyTapeMeasurements);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  /// Crea una copia consistente de SQLite usando `VACUUM INTO`.
  Future<void> vacuumIntoFile(String destinationPath) async {
    final escaped = destinationPath.replaceAll("'", "''");
    await customStatement("VACUUM INTO '$escaped'");
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'scale_s400_local.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
