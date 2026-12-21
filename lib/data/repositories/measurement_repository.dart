import 'package:drift/drift.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/logging/log_sanitizer.dart';
import '../../domain/ble_protocol/measurement_deduplicator.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/sync/sync_models.dart';
import '../db/app_database.dart';

class MeasurementRepository {
  MeasurementRepository(this._db);

  static const String canonicalPrimaryProfileUuid = 'scales400-primary-profile';

  final AppDatabase _db;

  Future<UserProfile> getOrCreateDefaultProfile() async {
    final existing =
        await (_db.select(_db.userProfiles)
              ..where((t) => t.deletedAtUtc.isNull() & t.isGuest.equals(false))
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAtUtc)])
              ..limit(1))
            .getSingleOrNull();

    if (existing != null) {
      return _mapProfile(existing);
    }

    final now = DateTime.now().toUtc();
    final profile = UserProfile(
      uuid: canonicalPrimaryProfileUuid,
      name: 'Usuario Principal',
      sex: Sex.male,
      birthDate: DateTime.utc(1992, 6, 15),
      heightCm: 178,
      scaleProfileSlot: 1,
      targetWeightKg: 75.0,
      targetFatPercent: 16.0,
      updatedAtUtc: now,
    );

    await upsertProfile(profile);
    return profile;
  }

  Stream<UserProfile?> watchPrimaryProfile() {
    return (_db.select(_db.userProfiles)
          ..where((t) => t.deletedAtUtc.isNull() & t.isGuest.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAtUtc)])
          ..limit(1))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _mapProfile(row));
  }

  Future<void> upsertProfile(UserProfile profile) async {
    await _db
        .into(_db.userProfiles)
        .insertOnConflictUpdate(
          UserProfilesCompanion(
            uuid: Value(profile.uuid),
            name: Value(profile.name),
            sex: Value(profile.sex.name),
            birthDate: Value(profile.birthDate.toUtc()),
            heightCm: Value(profile.heightCm),
            scaleProfileSlot: Value(profile.scaleProfileSlot),
            targetWeightKg: Value(profile.targetWeightKg),
            targetFatPercent: Value(profile.targetFatPercent),
            isGuest: Value(profile.isGuest),
            updatedAtUtc: Value(profile.updatedAtUtc.toUtc()),
            deletedAtUtc: Value(profile.deletedAtUtc?.toUtc()),
          ),
        );
  }

  Stream<List<Measurement>> watchActiveMeasurements(String userId) {
    final query = _db.select(_db.measurements)
      ..where((t) => t.userId.equals(userId) & t.deletedAtUtc.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.measuredAtUtc)]);

    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const <Measurement>[];
      final uuids = rows.map((r) => r.uuid).toList();
      final tagRows =
          await (_db.select(_db.measurementTags)..where(
                (t) => t.measurementUuid.isIn(uuids) & t.deletedAtUtc.isNull(),
              ))
              .get();

      final tagsByUuid = <String, List<String>>{};
      for (final tr in tagRows) {
        tagsByUuid.putIfAbsent(tr.measurementUuid, () => []).add(tr.tag);
      }

      return rows
          .map((r) => _mapMeasurement(r, tagsByUuid[r.uuid] ?? const []))
          .toList();
    });
  }

  Future<int> countActiveMeasurements(String userId) async {
    final countExp = _db.measurements.uuid.count();
    final query = _db.selectOnly(_db.measurements)
      ..addColumns([countExp])
      ..where(
        _db.measurements.userId.equals(userId) &
            _db.measurements.deletedAtUtc.isNull(),
      );
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<void> upsertMeasurement(Measurement m) async {
    await _db.transaction(() async {
      await _db.into(_db.measurements).insertOnConflictUpdate(_toCompanion(m));
      await (_db.delete(
        _db.measurementTags,
      )..where((t) => t.measurementUuid.equals(m.uuid))).go();
      for (final tag in m.tags.toSet()) {
        await _db
            .into(_db.measurementTags)
            .insert(
              MeasurementTagsCompanion(
                measurementUuid: Value(m.uuid),
                tag: Value(tag),
                updatedAtUtc: Value(m.updatedAtUtc.toUtc()),
              ),
            );
      }
    });
  }

  Future<void> insertBatch(List<Measurement> items) async {
    await _db.transaction(() async {
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.measurements,
          items.map(_toCompanion).toList(),
        );
        final tagCompanions = <MeasurementTagsCompanion>[];
        for (final m in items) {
          for (final tag in m.tags.toSet()) {
            tagCompanions.add(
              MeasurementTagsCompanion(
                measurementUuid: Value(m.uuid),
                tag: Value(tag),
                updatedAtUtc: Value(m.updatedAtUtc.toUtc()),
              ),
            );
          }
        }
        if (tagCompanions.isNotEmpty) {
          batch.insertAllOnConflictUpdate(_db.measurementTags, tagCompanions);
        }
      });
    });
  }

  Future<int> deleteMockHistory(String userId) async {
    return _db.transaction(() async {
      final mockIds =
          await (_db.select(_db.measurements)..where(
                (t) =>
                    t.userId.equals(userId) &
                    t.captureSource.equals(CaptureSource.mock.wire),
              ))
              .map((r) => r.uuid)
              .get();

      if (mockIds.isNotEmpty) {
        await (_db.delete(
          _db.measurementTags,
        )..where((t) => t.measurementUuid.isIn(mockIds))).go();
        await (_db.delete(
          _db.measurements,
        )..where((t) => t.uuid.isIn(mockIds))).go();
      }
      return mockIds.length;
    });
  }

  Future<void> replaceMockHistory({
    required String userId,
    required List<Measurement> newItems,
  }) async {
    await deleteMockHistory(userId);
    await insertBatch(newItems);
  }

  Future<void> softDeleteMeasurement(String uuid) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.measurements,
    )..where((t) => t.uuid.equals(uuid))).write(
      MeasurementsCompanion(deletedAtUtc: Value(now), updatedAtUtc: Value(now)),
    );
  }

  Future<void> restoreMeasurement(String uuid) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.measurements,
    )..where((t) => t.uuid.equals(uuid))).write(
      MeasurementsCompanion(
        deletedAtUtc: const Value(null),
        updatedAtUtc: Value(now),
      ),
    );
  }

  Future<void> toggleOutlier(String uuid, {required bool isOutlier}) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.measurements,
    )..where((t) => t.uuid.equals(uuid))).write(
      MeasurementsCompanion(
        isOutlier: Value(isOutlier),
        updatedAtUtc: Value(now),
      ),
    );
  }

  Future<void> appendDiagnosticLog({
    required String category,
    required String level,
    required String message,
  }) async {
    await _db
        .into(_db.diagnosticLogs)
        .insert(
          DiagnosticLogsCompanion(
            timestampUtc: Value(DateTime.now().toUtc()),
            category: Value(category),
            level: Value(level),
            messageSanitized: Value(sanitizeLogMessage(message)),
          ),
        );
  }

  Stream<List<DiagnosticLogEntry>> watchDiagnosticLogs({String? category}) {
    final q = _db.select(_db.diagnosticLogs)
      ..orderBy([(t) => OrderingTerm.desc(t.timestampUtc)])
      ..limit(200);
    if (category != null && category.isNotEmpty) {
      q.where((t) => t.category.equals(category));
    }
    return q.watch().map(
      (rows) => rows
          .map(
            (r) => DiagnosticLogEntry(
              id: r.id,
              timestampUtc: r.timestampUtc.toUtc(),
              category: r.category,
              level: r.level,
              messageSanitized: r.messageSanitized,
            ),
          )
          .toList(),
    );
  }

  Future<void> clearDiagnosticLogs() async {
    await _db.delete(_db.diagnosticLogs).go();
  }

  /// Guarda una medición aplicando deduplicación inteligente (ADR-003).
  Future<DedupAction> upsertWithDeduplication(Measurement incoming) async {
    final existing = await watchActiveMeasurements(incoming.userId).first;
    const dedup = MeasurementDeduplicator();
    final decision = dedup.evaluate(incoming: incoming, existing: existing);
    if (decision.action == DedupAction.skipDuplicate ||
        decision.measurement == null) {
      return DedupAction.skipDuplicate;
    }
    await upsertMeasurement(decision.measurement!);
    return decision.action;
  }

  // ---- Sync Peers, Outbox y Delta Sync (ADR-002 / ADR-005) ----------------

  Stream<List<SyncPeerRecord>> watchSyncPeers() {
    return (_db.select(
      _db.syncPeers,
    )..orderBy([(t) => OrderingTerm.desc(t.pairedAtUtc)])).watch().map(
      (rows) => rows
          .map(
            (r) => SyncPeerRecord(
              peerDeviceId: r.peerDeviceId,
              displayName: r.displayName,
              lastKnownIp: r.lastKnownIp,
              port: r.port,
              lastSyncCursorUtc: r.lastSyncCursorUtc?.toUtc(),
              pairedAtUtc: r.pairedAtUtc.toUtc(),
            ),
          )
          .toList(),
    );
  }

  Future<void> upsertSyncPeer(SyncPeerRecord peer) async {
    await _db
        .into(_db.syncPeers)
        .insertOnConflictUpdate(
          SyncPeersCompanion(
            peerDeviceId: Value(peer.peerDeviceId),
            displayName: Value(peer.displayName),
            lastKnownIp: Value(peer.lastKnownIp),
            port: Value(peer.port),
            lastSyncCursorUtc: Value(peer.lastSyncCursorUtc?.toUtc()),
            pairedAtUtc: Value(peer.pairedAtUtc.toUtc()),
          ),
        );
  }

  Future<void> updatePeerCursor(
    String peerDeviceId,
    DateTime cursorUtc, {
    String? lastKnownIp,
    int? port,
  }) async {
    await (_db.update(
      _db.syncPeers,
    )..where((t) => t.peerDeviceId.equals(peerDeviceId))).write(
      SyncPeersCompanion(
        lastSyncCursorUtc: Value(cursorUtc.toUtc()),
        lastKnownIp: lastKnownIp != null
            ? Value(lastKnownIp)
            : const Value.absent(),
        port: port != null ? Value(port) : const Value.absent(),
      ),
    );
  }

  Future<void> deleteSyncPeer(String peerDeviceId) async {
    await (_db.delete(
      _db.syncPeers,
    )..where((t) => t.peerDeviceId.equals(peerDeviceId))).go();
  }

  Future<int> enqueueOutbox({
    required String target,
    required String entityType,
    required String entityUuid,
    String operation = 'upsert',
  }) {
    return _db
        .into(_db.syncOutbox)
        .insert(
          SyncOutboxCompanion(
            target: Value(target),
            entityType: Value(entityType),
            entityUuid: Value(entityUuid),
            operation: Value(operation),
            status: const Value('pending'),
          ),
        );
  }

  Future<List<SyncOutboxData>> getPendingOutbox(String target) {
    return (_db.select(_db.syncOutbox)..where(
          (t) =>
              t.target.equals(target) &
              (t.status.equals('pending') | t.status.equals('failed')),
        ))
        .get();
  }

  Future<void> markOutboxDone(int id) async {
    await (_db.update(_db.syncOutbox)..where((t) => t.id.equals(id))).write(
      const SyncOutboxCompanion(status: Value('done')),
    );
  }

  Future<void> markOutboxFailed(int id, String error) async {
    final row = await (_db.select(
      _db.syncOutbox,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    final retries = (row?.retryCount ?? 0) + 1;
    await (_db.update(_db.syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('failed'),
        retryCount: Value(retries),
        nextRetryAtUtc: Value(
          DateTime.now().toUtc().add(Duration(seconds: 30 * retries)),
        ),
        lastError: Value(sanitizeLogMessage(error)),
      ),
    );
  }

  Future<List<UserProfile>> getAllProfilesForSync({DateTime? sinceUtc}) async {
    final q = _db.select(_db.userProfiles);
    if (sinceUtc != null) {
      q.where((t) => t.updatedAtUtc.isBiggerOrEqualValue(sinceUtc.toUtc()));
    }
    final rows = await q.get();
    return rows.map(_mapProfile).toList();
  }

  Future<List<Measurement>> getAllMeasurementsForSync({
    DateTime? sinceUtc,
  }) async {
    final q = _db.select(_db.measurements);
    if (sinceUtc != null) {
      q.where(
        (t) =>
            t.captureSource.isNotValue(CaptureSource.mock.wire) &
            t.updatedAtUtc.isBiggerOrEqualValue(sinceUtc.toUtc()),
      );
    } else {
      q.where((t) => t.captureSource.isNotValue(CaptureSource.mock.wire));
    }
    final rows = await q.get();
    if (rows.isEmpty) return const [];
    final uuids = rows.map((r) => r.uuid).toList();
    final tagRows = await (_db.select(
      _db.measurementTags,
    )..where((t) => t.measurementUuid.isIn(uuids))).get();
    final tagsByUuid = <String, List<String>>{};
    for (final tr in tagRows) {
      if (tr.deletedAtUtc == null) {
        tagsByUuid.putIfAbsent(tr.measurementUuid, () => []).add(tr.tag);
      }
    }
    return rows
        .map((r) => _mapMeasurement(r, tagsByUuid[r.uuid] ?? const []))
        .toList();
  }

  Future<void> applySyncMergeTransaction({
    required List<UserProfile> profiles,
    required List<Measurement> measurements,
  }) async {
    await _db.transaction(() async {
      for (final p in profiles) {
        await upsertProfile(p);
      }
      if (measurements.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(
            _db.measurements,
            measurements.map(_toCompanion).toList(),
          );
          final tags = <MeasurementTagsCompanion>[];
          for (final m in measurements) {
            for (final t in m.tags.toSet()) {
              tags.add(
                MeasurementTagsCompanion(
                  measurementUuid: Value(m.uuid),
                  tag: Value(t),
                  updatedAtUtc: Value(m.updatedAtUtc.toUtc()),
                ),
              );
            }
          }
          if (tags.isNotEmpty) {
            batch.insertAllOnConflictUpdate(_db.measurementTags, tags);
          }
        });
      }

      // Reconciliar perfiles primarios duplicados (ej. instalaciones previas
      // donde Windows y Android generaron UUIDs distintos por defecto).
      final activePrimaries = await (_db.select(
        _db.userProfiles,
      )..where((t) => t.deletedAtUtc.isNull() & t.isGuest.equals(false))).get();
      if (activePrimaries.length > 1) {
        activePrimaries.sort((a, b) {
          final aIsDefault = a.name.trim() == 'Usuario Principal';
          final bIsDefault = b.name.trim() == 'Usuario Principal';
          if (aIsDefault != bIsDefault) {
            return aIsDefault ? 1 : -1;
          }
          return b.updatedAtUtc.compareTo(a.updatedAtUtc);
        });
        final winner = activePrimaries.first;
        final now = DateTime.now().toUtc();
        for (final loser in activePrimaries.skip(1)) {
          await (_db.update(_db.measurements)
                ..where((t) => t.userId.equals(loser.uuid)))
              .write(MeasurementsCompanion(userId: Value(winner.uuid)));
          await (_db.update(
            _db.userProfiles,
          )..where((t) => t.uuid.equals(loser.uuid))).write(
            UserProfilesCompanion(
              deletedAtUtc: Value(now),
              updatedAtUtc: Value(now),
            ),
          );
        }
      }
    });
  }

  MeasurementsCompanion _toCompanion(Measurement m) {
    return MeasurementsCompanion(
      uuid: Value(m.uuid),
      userId: Value(m.userId),
      measuredAtUtc: Value(m.measuredAtUtc.toUtc()),
      updatedAtUtc: Value(m.updatedAtUtc.toUtc()),
      deletedAtUtc: Value(m.deletedAtUtc?.toUtc()),
      sourceDeviceId: Value(m.sourceDeviceId),
      captureSource: Value(m.captureSource.wire),
      evaluationSource: Value(m.evaluationSource.wire),
      weightKg: Value(m.weightKg),
      bmi: Value(m.bmi),
      fatPercent: Value(m.fatPercent),
      fatMassKg: Value(m.fatMassKg),
      muscleMassKg: Value(m.muscleMassKg),
      musclePercent: Value(m.musclePercent),
      fatFreeMassKg: Value(m.fatFreeMassKg),
      waterPercent: Value(m.waterPercent),
      waterMassKg: Value(m.waterMassKg),
      boneMassKg: Value(m.boneMassKg),
      bonePercent: Value(m.bonePercent),
      visceralFat: Value(m.visceralFat),
      proteinPercent: Value(m.proteinPercent),
      proteinMassKg: Value(m.proteinMassKg),
      bmrKcalDay: Value(m.bmrKcalDay),
      idealWeightKg: Value(m.idealWeightKg),
      heartRateBpm: Value(m.heartRateBpm),
      metabolicAgeYears: Value(m.metabolicAgeYears),
      bodyTypeCode: Value(m.bodyTypeCode),
      bodyTypeName: Value(m.bodyTypeName),
      bodyScore: Value(m.bodyScore),
      impedance50khzOhm: Value(m.impedance50khzOhm),
      impedance250khzOhm: Value(m.impedance250khzOhm),
      impedanceRatio: Value(m.computedImpedanceRatio),
      isOutlier: Value(m.isOutlier),
      note: Value(m.note),
      frameCounter: Value(m.frameCounter),
      deviceTimestamp: Value(m.deviceTimestamp),
      rawPayload: Value(m.rawPayload),
    );
  }

  UserProfile _mapProfile(UserProfileRow row) {
    return UserProfile(
      uuid: row.uuid,
      name: row.name,
      sex: Sex.fromWire(row.sex),
      birthDate: row.birthDate.toUtc(),
      heightCm: row.heightCm,
      scaleProfileSlot: row.scaleProfileSlot,
      targetWeightKg: row.targetWeightKg,
      targetFatPercent: row.targetFatPercent,
      isGuest: row.isGuest,
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
    );
  }

  Measurement _mapMeasurement(MeasurementRow row, List<String> tags) {
    return Measurement(
      uuid: row.uuid,
      userId: row.userId,
      measuredAtUtc: row.measuredAtUtc.toUtc(),
      updatedAtUtc: row.updatedAtUtc.toUtc(),
      deletedAtUtc: row.deletedAtUtc?.toUtc(),
      sourceDeviceId: row.sourceDeviceId,
      captureSource: CaptureSource.fromWire(row.captureSource),
      evaluationSource: EvaluationSource.fromWire(row.evaluationSource),
      weightKg: row.weightKg,
      bmi: row.bmi,
      fatPercent: row.fatPercent,
      fatMassKg: row.fatMassKg,
      muscleMassKg: row.muscleMassKg,
      musclePercent: row.musclePercent,
      fatFreeMassKg: row.fatFreeMassKg,
      waterPercent: row.waterPercent,
      waterMassKg: row.waterMassKg,
      boneMassKg: row.boneMassKg,
      bonePercent: row.bonePercent,
      visceralFat: row.visceralFat,
      proteinPercent: row.proteinPercent,
      proteinMassKg: row.proteinMassKg,
      bmrKcalDay: row.bmrKcalDay,
      idealWeightKg: row.idealWeightKg,
      heartRateBpm: row.heartRateBpm,
      metabolicAgeYears: row.metabolicAgeYears,
      bodyTypeCode: row.bodyTypeCode,
      bodyTypeName: row.bodyTypeName,
      bodyScore: row.bodyScore,
      impedance50khzOhm: row.impedance50khzOhm,
      impedance250khzOhm: row.impedance250khzOhm,
      impedanceRatio: row.impedanceRatio,
      isOutlier: row.isOutlier,
      note: row.note,
      tags: tags,
      frameCounter: row.frameCounter,
      deviceTimestamp: row.deviceTimestamp,
      rawPayload: row.rawPayload,
    );
  }
}
