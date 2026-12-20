import '../models/measurement.dart';

enum DedupAction { insertNew, skipDuplicate, upgradeExisting }

class DedupDecision {
  const DedupDecision({required this.action, this.measurement});

  final DedupAction action;
  final Measurement? measurement;
}

/// Deduplicación inteligente de mediciones BLE / importadas / manuales.
///
/// Detecta duplicados por `deviceTimestamp`, `frameCounter` y ventana de
/// tolerancia (`±120 s` y `±0.15 kg`), priorizando la fuente de mayor riqueza
/// (`bleGattOffline > bleGattLive > blePassive > imported > manual > mock`).
class MeasurementDeduplicator {
  const MeasurementDeduplicator({
    this.timeTolerance = const Duration(seconds: 120),
    this.weightToleranceKg = 0.15,
  });

  final Duration timeTolerance;
  final double weightToleranceKg;

  static int richnessRank(CaptureSource source) {
    return switch (source) {
      CaptureSource.bleGattOffline => 5,
      CaptureSource.bleGattLive => 4,
      CaptureSource.blePassive => 3,
      CaptureSource.imported => 2,
      CaptureSource.manual => 1,
      CaptureSource.mock => 0,
    };
  }

  DedupDecision evaluate({
    required Measurement incoming,
    required List<Measurement> existing,
  }) {
    for (final current in existing) {
      if (current.isDeleted || current.userId != incoming.userId) continue;

      final sameUuid = current.uuid == incoming.uuid;
      final sameDeviceTs =
          incoming.deviceTimestamp != null &&
          current.deviceTimestamp != null &&
          incoming.deviceTimestamp == current.deviceTimestamp &&
          (current.weightKg - incoming.weightKg).abs() <= weightToleranceKg;

      final timeDiff = current.measuredAtUtc
          .difference(incoming.measuredAtUtc)
          .abs();
      final weightDiff = (current.weightKg - incoming.weightKg).abs();

      final sameFrame =
          incoming.frameCounter != null &&
          current.frameCounter != null &&
          incoming.frameCounter == current.frameCounter &&
          timeDiff <= const Duration(seconds: 30) &&
          weightDiff <= weightToleranceKg;

      final withinWindow =
          timeDiff <= timeTolerance && weightDiff <= weightToleranceKg;

      if (!(sameUuid || sameDeviceTs || sameFrame || withinWindow)) {
        continue;
      }

      final incomingRank = richnessRank(incoming.captureSource);
      final existingRank = richnessRank(current.captureSource);

      if (incomingRank > existingRank) {
        final merged = _upgradeRecord(existing: current, incoming: incoming);
        return DedupDecision(
          action: DedupAction.upgradeExisting,
          measurement: merged,
        );
      }

      return const DedupDecision(action: DedupAction.skipDuplicate);
    }

    return DedupDecision(action: DedupAction.insertNew, measurement: incoming);
  }

  Measurement _upgradeRecord({
    required Measurement existing,
    required Measurement incoming,
  }) {
    final mergedTags = <String>{...existing.tags, ...incoming.tags}.toList();
    return Measurement(
      uuid: existing.uuid, // Preservar identidad original para sync
      userId: existing.userId,
      measuredAtUtc: incoming.measuredAtUtc,
      updatedAtUtc: DateTime.now().toUtc(),
      sourceDeviceId: incoming.sourceDeviceId,
      captureSource: incoming.captureSource,
      evaluationSource: incoming.evaluationSource,
      weightKg: incoming.weightKg,
      bmi: incoming.bmi ?? existing.bmi,
      fatPercent: incoming.fatPercent ?? existing.fatPercent,
      fatMassKg: incoming.fatMassKg ?? existing.fatMassKg,
      muscleMassKg: incoming.muscleMassKg ?? existing.muscleMassKg,
      musclePercent: incoming.musclePercent ?? existing.musclePercent,
      fatFreeMassKg: incoming.fatFreeMassKg ?? existing.fatFreeMassKg,
      waterPercent: incoming.waterPercent ?? existing.waterPercent,
      waterMassKg: incoming.waterMassKg ?? existing.waterMassKg,
      boneMassKg: incoming.boneMassKg ?? existing.boneMassKg,
      bonePercent: incoming.bonePercent ?? existing.bonePercent,
      visceralFat: incoming.visceralFat ?? existing.visceralFat,
      proteinPercent: incoming.proteinPercent ?? existing.proteinPercent,
      proteinMassKg: incoming.proteinMassKg ?? existing.proteinMassKg,
      bmrKcalDay: incoming.bmrKcalDay ?? existing.bmrKcalDay,
      idealWeightKg: incoming.idealWeightKg ?? existing.idealWeightKg,
      heartRateBpm: incoming.heartRateBpm ?? existing.heartRateBpm,
      metabolicAgeYears:
          incoming.metabolicAgeYears ?? existing.metabolicAgeYears,
      bodyTypeCode: incoming.bodyTypeCode ?? existing.bodyTypeCode,
      bodyTypeName: incoming.bodyTypeName ?? existing.bodyTypeName,
      bodyScore: incoming.bodyScore ?? existing.bodyScore,
      impedance50khzOhm:
          incoming.impedance50khzOhm ?? existing.impedance50khzOhm,
      impedance250khzOhm:
          incoming.impedance250khzOhm ?? existing.impedance250khzOhm,
      impedanceRatio:
          incoming.computedImpedanceRatio ?? existing.computedImpedanceRatio,
      isOutlier: existing.isOutlier,
      note: existing.note ?? incoming.note,
      tags: mergedTags,
      frameCounter: existing.frameCounter ?? incoming.frameCounter,
      deviceTimestamp: incoming.deviceTimestamp ?? existing.deviceTimestamp,
      rawPayload: incoming.rawPayload ?? existing.rawPayload,
    );
  }
}
