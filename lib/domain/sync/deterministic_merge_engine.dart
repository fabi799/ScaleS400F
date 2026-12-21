import '../ble_protocol/measurement_deduplicator.dart';
import '../models/body_tape_measurement.dart';
import '../models/measurement.dart';
import '../models/user_profile.dart';
import 'sync_models.dart';

class MergeOutcome {
  const MergeOutcome({
    required this.profilesToUpsert,
    required this.measurementsToUpsert,
    this.bodyTapeToUpsert = const [],
    required this.mergedCount,
    required this.skippedCount,
  });

  final List<UserProfile> profilesToUpsert;
  final List<Measurement> measurementsToUpsert;
  final List<BodyTapeMeasurement> bodyTapeToUpsert;
  final int mergedCount;
  final int skippedCount;
}

/// Motor de merge determinista (ADR-002 / ADR-005):
/// - Por `uuid`: Last-Write-Wins en `(updatedAtUtc, sourceDeviceId)` preservando
///   *soft deletes* (`deletedAtUtc`) sin resucitar registros borrados.
/// - Entre `uuid` distintos: deduplicación semántica por ventana (`±120 s` y
///   `±0.15 kg`) manteniendo la fuente de mayor riqueza.
class DeterministicMergeEngine {
  const DeterministicMergeEngine({MeasurementDeduplicator? deduplicator})
    : _deduplicator = deduplicator ?? const MeasurementDeduplicator();

  final MeasurementDeduplicator _deduplicator;

  MergeOutcome merge({
    required List<UserProfile> localProfiles,
    required List<Measurement> localMeasurements,
    List<BodyTapeMeasurement> localBodyTape = const [],
    required SyncBundle remoteBundle,
  }) {
    final localProfileMap = {for (final p in localProfiles) p.uuid: p};
    final profilesToUpsert = <UserProfile>[];

    for (final remote in remoteBundle.profiles) {
      final local = localProfileMap[remote.uuid];
      if (local == null || remote.updatedAtUtc.isAfter(local.updatedAtUtc)) {
        profilesToUpsert.add(remote);
      }
    }

    final localByUuid = {for (final m in localMeasurements) m.uuid: m};
    final activeLocal = localMeasurements.where((m) => !m.isDeleted).toList();
    final measurementsToUpsert = <Measurement>[];
    var skipped = 0;

    for (final remote in remoteBundle.measurements) {
      final local = localByUuid[remote.uuid];
      if (local != null) {
        final remoteWins = _doesRemoteWin(local: local, remote: remote);
        if (remoteWins) {
          measurementsToUpsert.add(remote);
        } else {
          skipped++;
        }
        continue;
      }

      // Si es tombstone remoto y no existía en local, guardarlo para no perderlo
      if (remote.isDeleted) {
        measurementsToUpsert.add(remote);
        continue;
      }

      // Deduplicación semántica frente a registros activos locales con otro UUID
      final decision = _deduplicator.evaluate(
        incoming: remote,
        existing: activeLocal,
      );
      if (decision.action == DedupAction.skipDuplicate ||
          decision.measurement == null) {
        skipped++;
      } else {
        measurementsToUpsert.add(decision.measurement!);
        activeLocal.add(decision.measurement!);
      }
    }

    final localTapeByUuid = {for (final b in localBodyTape) b.uuid: b};
    final bodyTapeToUpsert = <BodyTapeMeasurement>[];
    for (final remote in remoteBundle.bodyTapeMeasurements) {
      final local = localTapeByUuid[remote.uuid];
      if (local == null) {
        bodyTapeToUpsert.add(remote);
        continue;
      }
      final cmp = remote.updatedAtUtc.compareTo(local.updatedAtUtc);
      if (cmp > 0 || (cmp == 0 && remote.isDeleted && !local.isDeleted)) {
        bodyTapeToUpsert.add(remote);
      } else {
        skipped++;
      }
    }

    return MergeOutcome(
      profilesToUpsert: profilesToUpsert,
      measurementsToUpsert: measurementsToUpsert,
      bodyTapeToUpsert: bodyTapeToUpsert,
      mergedCount: measurementsToUpsert.length + bodyTapeToUpsert.length,
      skippedCount: skipped,
    );
  }

  bool _doesRemoteWin({
    required Measurement local,
    required Measurement remote,
  }) {
    final cmp = remote.updatedAtUtc.compareTo(local.updatedAtUtc);
    if (cmp > 0) return true;
    if (cmp < 0) return false;
    // Empate exacto de timestamp: desempate determinista por sourceDeviceId
    return remote.sourceDeviceId.compareTo(local.sourceDeviceId) > 0;
  }
}
