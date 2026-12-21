enum Sex {
  male,
  female;

  String get label => switch (this) {
    Sex.male => 'Hombre',
    Sex.female => 'Mujer',
  };

  static Sex fromWire(String raw) {
    return raw.toLowerCase() == 'female' ? Sex.female : Sex.male;
  }
}

class UserProfile {
  const UserProfile({
    required this.uuid,
    required this.name,
    required this.sex,
    required this.birthDate,
    required this.heightCm,
    this.scaleProfileSlot,
    this.targetWeightKg,
    this.targetFatPercent,
    this.isGuest = false,
    required this.updatedAtUtc,
    this.deletedAtUtc,
  });

  final String uuid;
  final String name;
  final Sex sex;
  final DateTime birthDate;
  final int heightCm;
  final int? scaleProfileSlot;
  final double? targetWeightKg;
  final double? targetFatPercent;
  final bool isGuest;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;

  int ageYearsAt([DateTime? reference]) {
    final now = reference ?? DateTime.now().toUtc();
    var years = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      years -= 1;
    }
    return years.clamp(6, 120);
  }

  UserProfile copyWith({
    String? name,
    Sex? sex,
    DateTime? birthDate,
    int? heightCm,
    int? scaleProfileSlot,
    double? targetWeightKg,
    bool clearTargetWeight = false,
    double? targetFatPercent,
    bool clearTargetFat = false,
    bool? isGuest,
    DateTime? updatedAtUtc,
    DateTime? deletedAtUtc,
  }) {
    return UserProfile(
      uuid: uuid,
      name: name ?? this.name,
      sex: sex ?? this.sex,
      birthDate: birthDate ?? this.birthDate,
      heightCm: heightCm ?? this.heightCm,
      scaleProfileSlot: scaleProfileSlot ?? this.scaleProfileSlot,
      targetWeightKg: clearTargetWeight
          ? null
          : (targetWeightKg ?? this.targetWeightKg),
      targetFatPercent: clearTargetFat
          ? null
          : (targetFatPercent ?? this.targetFatPercent),
      isGuest: isGuest ?? this.isGuest,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
    );
  }
}
