enum CaptureSource {
  bleGattOffline('ble_gatt_offline', 'Backfill S400'),
  bleGattLive('ble_gatt_live', 'BLE GATT Live'),
  blePassive('ble_passive', 'BLE Pasivo'),
  imported('imported', 'Importado'),
  manual('manual', 'Manual'),
  mock('mock', 'Simulador');

  const CaptureSource(this.wire, this.label);

  final String wire;
  final String label;

  static CaptureSource fromWire(String raw) {
    return CaptureSource.values.firstWhere(
      (e) => e.wire == raw,
      orElse: () => CaptureSource.manual,
    );
  }
}

enum EvaluationSource {
  scaleNative('scale_native', 'Evaluación nativa S400'),
  formulaFallback('formula_fallback', 'Fórmula local'),
  imported('imported', 'Importado'),
  manual('manual', 'Manual');

  const EvaluationSource(this.wire, this.label);

  final String wire;
  final String label;

  static EvaluationSource fromWire(String raw) {
    return EvaluationSource.values.firstWhere(
      (e) => e.wire == raw,
      orElse: () => EvaluationSource.formulaFallback,
    );
  }
}

/// Medición corporal completa compatible con la Xiaomi Scale S400.
///
/// Nomenclatura estricta ADR-004:
/// - [impedance50khzOhm]: baja frecuencia (50 kHz), mayor resistencia en Ω.
/// - [impedance250khzOhm]: alta frecuencia (250 kHz), menor resistencia en Ω.
class Measurement {
  const Measurement({
    required this.uuid,
    required this.userId,
    required this.measuredAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.sourceDeviceId,
    required this.captureSource,
    required this.evaluationSource,
    required this.weightKg,
    this.bmi,
    this.fatPercent,
    this.fatMassKg,
    this.muscleMassKg,
    this.musclePercent,
    this.fatFreeMassKg,
    this.waterPercent,
    this.waterMassKg,
    this.boneMassKg,
    this.bonePercent,
    this.visceralFat,
    this.proteinPercent,
    this.proteinMassKg,
    this.bmrKcalDay,
    this.idealWeightKg,
    this.heartRateBpm,
    this.metabolicAgeYears,
    this.bodyTypeCode,
    this.bodyTypeName,
    this.bodyScore,
    this.impedance50khzOhm,
    this.impedance250khzOhm,
    this.impedanceRatio,
    this.isOutlier = false,
    this.note,
    this.tags = const [],
    this.frameCounter,
    this.deviceTimestamp,
    this.rawPayload,
  });

  final String uuid;
  final String userId;
  final DateTime measuredAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String sourceDeviceId;
  final CaptureSource captureSource;
  final EvaluationSource evaluationSource;

  final double weightKg;
  final double? bmi;
  final double? fatPercent;
  final double? fatMassKg;
  final double? muscleMassKg;
  final double? musclePercent;
  final double? fatFreeMassKg;
  final double? waterPercent;
  final double? waterMassKg;
  final double? boneMassKg;
  final double? bonePercent;
  final double? visceralFat;
  final double? proteinPercent;
  final double? proteinMassKg;
  final int? bmrKcalDay;
  final double? idealWeightKg;
  final int? heartRateBpm;

  final int? metabolicAgeYears;
  final int? bodyTypeCode;
  final String? bodyTypeName;
  final int? bodyScore;

  final double? impedance50khzOhm;
  final double? impedance250khzOhm;
  final double? impedanceRatio;

  final bool isOutlier;
  final String? note;
  final List<String> tags;
  final int? frameCounter;
  final int? deviceTimestamp;
  final String? rawPayload;

  bool get isDeleted => deletedAtUtc != null;

  double? get computedImpedanceRatio {
    if (impedanceRatio != null) return impedanceRatio;
    if (impedance50khzOhm != null &&
        impedance50khzOhm! > 0 &&
        impedance250khzOhm != null &&
        impedance250khzOhm! > 0) {
      return impedance250khzOhm! / impedance50khzOhm!;
    }
    return null;
  }

  Measurement copyWith({
    DateTime? updatedAtUtc,
    DateTime? deletedAtUtc,
    bool clearDeletedAt = false,
    bool? isOutlier,
    String? note,
    List<String>? tags,
  }) {
    return Measurement(
      uuid: uuid,
      userId: userId,
      measuredAtUtc: measuredAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: clearDeletedAt ? null : (deletedAtUtc ?? this.deletedAtUtc),
      sourceDeviceId: sourceDeviceId,
      captureSource: captureSource,
      evaluationSource: evaluationSource,
      weightKg: weightKg,
      bmi: bmi,
      fatPercent: fatPercent,
      fatMassKg: fatMassKg,
      muscleMassKg: muscleMassKg,
      musclePercent: musclePercent,
      fatFreeMassKg: fatFreeMassKg,
      waterPercent: waterPercent,
      waterMassKg: waterMassKg,
      boneMassKg: boneMassKg,
      bonePercent: bonePercent,
      visceralFat: visceralFat,
      proteinPercent: proteinPercent,
      proteinMassKg: proteinMassKg,
      bmrKcalDay: bmrKcalDay,
      idealWeightKg: idealWeightKg,
      heartRateBpm: heartRateBpm,
      metabolicAgeYears: metabolicAgeYears,
      bodyTypeCode: bodyTypeCode,
      bodyTypeName: bodyTypeName,
      bodyScore: bodyScore,
      impedance50khzOhm: impedance50khzOhm,
      impedance250khzOhm: impedance250khzOhm,
      impedanceRatio: impedanceRatio,
      isOutlier: isOutlier ?? this.isOutlier,
      note: note ?? this.note,
      tags: tags ?? this.tags,
      frameCounter: frameCounter,
      deviceTimestamp: deviceTimestamp,
      rawPayload: rawPayload,
    );
  }
}
