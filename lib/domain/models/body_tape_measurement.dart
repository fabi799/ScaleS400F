class BodyTapeMeasurement {
  const BodyTapeMeasurement({
    required this.uuid,
    required this.userId,
    required this.measuredAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.thighCm,
    this.note,
  });

  final String uuid;
  final String userId;
  final DateTime measuredAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? thighCm;
  final String? note;

  bool get isDeleted => deletedAtUtc != null;

  bool get hasAnyMeasurement =>
      chestCm != null || waistCm != null || hipsCm != null || thighCm != null;

  BodyTapeMeasurement copyWith({
    String? uuid,
    String? userId,
    DateTime? measuredAtUtc,
    DateTime? updatedAtUtc,
    DateTime? deletedAtUtc,
    bool clearDeletedAt = false,
    double? chestCm,
    bool clearChestCm = false,
    double? waistCm,
    bool clearWaistCm = false,
    double? hipsCm,
    bool clearHipsCm = false,
    double? thighCm,
    bool clearThighCm = false,
    String? note,
    bool clearNote = false,
  }) {
    return BodyTapeMeasurement(
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      measuredAtUtc: measuredAtUtc ?? this.measuredAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: clearDeletedAt ? null : (deletedAtUtc ?? this.deletedAtUtc),
      chestCm: clearChestCm ? null : (chestCm ?? this.chestCm),
      waistCm: clearWaistCm ? null : (waistCm ?? this.waistCm),
      hipsCm: clearHipsCm ? null : (hipsCm ?? this.hipsCm),
      thighCm: clearThighCm ? null : (thighCm ?? this.thighCm),
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toJson() => {
    'uuid': uuid,
    'user_id': userId,
    'measured_at_utc': measuredAtUtc.toUtc().toIso8601String(),
    'updated_at_utc': updatedAtUtc.toUtc().toIso8601String(),
    'deleted_at_utc': deletedAtUtc?.toUtc().toIso8601String(),
    'chest_cm': chestCm,
    'waist_cm': waistCm,
    'hips_cm': hipsCm,
    'thigh_cm': thighCm,
    'note': note,
  };

  factory BodyTapeMeasurement.fromJson(Map<String, dynamic> map) {
    return BodyTapeMeasurement(
      uuid: map['uuid'] as String,
      userId: map['user_id'] as String,
      measuredAtUtc: DateTime.parse(map['measured_at_utc'] as String).toUtc(),
      updatedAtUtc: DateTime.parse(map['updated_at_utc'] as String).toUtc(),
      deletedAtUtc: map['deleted_at_utc'] != null
          ? DateTime.parse(map['deleted_at_utc'] as String).toUtc()
          : null,
      chestCm: (map['chest_cm'] as num?)?.toDouble(),
      waistCm: (map['waist_cm'] as num?)?.toDouble(),
      hipsCm: (map['hips_cm'] as num?)?.toDouble(),
      thighCm: (map['thigh_cm'] as num?)?.toDouble(),
      note: map['note'] as String?,
    );
  }
}
