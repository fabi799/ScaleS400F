import 'dart:math' as math;

import '../models/metric_definition.dart';
import '../models/user_profile.dart';

class BodyCompositionResult {
  const BodyCompositionResult({
    required this.bmi,
    required this.idealWeightKg,
    required this.bmrKcalDay,
    required this.fatPercent,
    required this.fatMassKg,
    required this.muscleMassKg,
    required this.musclePercent,
    required this.fatFreeMassKg,
    required this.waterPercent,
    required this.waterMassKg,
    required this.boneMassKg,
    required this.bonePercent,
    required this.visceralFat,
    required this.proteinPercent,
    required this.proteinMassKg,
    required this.metabolicAgeYears,
    required this.bodyTypeCode,
    required this.bodyTypeName,
    required this.bodyScore,
  });

  final double bmi;
  final double idealWeightKg;
  final int bmrKcalDay;
  final double fatPercent;
  final double fatMassKg;
  final double muscleMassKg;
  final double musclePercent;
  final double fatFreeMassKg;
  final double waterPercent;
  final double waterMassKg;
  final double boneMassKg;
  final double bonePercent;
  final double visceralFat;
  final double proteinPercent;
  final double proteinMassKg;
  final int metabolicAgeYears;
  final int bodyTypeCode;
  final String bodyTypeName;
  final int bodyScore;
}

/// Motor limpio en Dart puro para estimar composición corporal a partir de
/// peso, impedancia de 50 kHz (`impedance50khzOhm`) y perfil de usuario.
///
/// Se utiliza como fallback en modo Pasivo / Live cuando la báscula no emite
/// su evaluación nativa completa (ver ADR-003).
class BodyCompositionCalculator {
  const BodyCompositionCalculator();

  static double _round1(double v) => (v * 10).roundToDouble() / 10;
  static double _round2(double v) => (v * 100).roundToDouble() / 100;
  static double _clamp(double v, double lo, double hi) =>
      math.max(lo, math.min(hi, v));

  BodyCompositionResult compute({
    required double weightKg,
    required double impedance50khzOhm,
    required UserProfile profile,
    DateTime? at,
  }) {
    final age = profile.ageYearsAt(at);
    final h = profile.heightCm.toDouble();
    final isFemale = profile.sex == Sex.female;

    final bmi = _clamp(weightKg / math.pow(h / 100.0, 2), 10, 90);
    final idealWeight = isFemale ? (h - 70) * 0.6 : (h - 80) * 0.7;

    // Masa magra estimada (ecuación bioimpedancia de referencia)
    final lbmBase =
        (h * 9.058 / 100.0) * (h / 100.0) +
        weightKg * 0.32 +
        12.226 -
        impedance50khzOhm * 0.0068 -
        age * 0.0542;

    final adjust = isFemale ? (age <= 49 ? 9.25 : 7.25) : 0.8;
    var coef = 1.0;
    if (!isFemale && weightKg < 61) {
      coef = 0.98;
    } else if (isFemale && weightKg > 60) {
      coef = h > 160 ? 1.03 : 0.96;
    } else if (isFemale && weightKg < 50) {
      coef = h > 160 ? 1.03 : 1.02;
    }

    var fatPct = (1.0 - (((lbmBase - adjust) * coef) / weightKg)) * 100.0;
    if (fatPct > 63) fatPct = 75;
    fatPct = _clamp(fatPct, 5, 75);

    var waterRaw = (100.0 - fatPct) * 0.7;
    final waterCoef = waterRaw <= 50 ? 1.02 : 0.98;
    if (waterRaw * waterCoef >= 65) waterRaw = 75 / waterCoef;
    final waterPct = _clamp(waterRaw * waterCoef, 35, 75);

    final boneBase = isFemale ? 0.245691014 : 0.18016894;
    var boneMass = (boneBase - (lbmBase * 0.05158)) * -1;
    boneMass = boneMass > 2.2 ? boneMass + 0.1 : boneMass - 0.1;
    if (isFemale && boneMass > 5.1) boneMass = 8.0;
    if (!isFemale && boneMass > 5.2) boneMass = 8.0;
    boneMass = _clamp(boneMass, 0.5, 8.0);

    final fatMass = weightKg * (fatPct / 100.0);
    final fatFreeMass = math.max(10.0, weightKg - fatMass);
    var muscleMass = weightKg - fatMass - boneMass;
    if (isFemale && muscleMass >= 84) muscleMass = 120;
    if (!isFemale && muscleMass >= 93.5) muscleMass = 120;
    muscleMass = _clamp(muscleMass, 10, 120);

    final musclePct = _clamp((muscleMass / weightKg) * 100.0, 20, 85);
    final bonePct = _clamp((boneMass / weightKg) * 100.0, 1, 12);
    final waterMass = weightKg * (waterPct / 100.0);
    final proteinPct = _clamp(
      (muscleMass / weightKg) * 100.0 - waterPct,
      5,
      32,
    );
    final proteinMass = weightKg * (proteinPct / 100.0);

    var bmr = isFemale
        ? 864.6 + (weightKg * 10.2036) - (h * 0.39336) - (age * 6.204)
        : 877.8 + (weightKg * 14.916) - (h * 0.726) - (age * 8.976);
    if (!isFemale && bmr > 2322) bmr = 2322;
    if (isFemale && bmr > 2996) bmr = 2996;
    bmr = _clamp(bmr, 500, 5000);

    final metabolicAge = _clamp(
      isFemale
          ? (h * -1.1165 +
                weightKg * 1.5784 +
                age * 0.4615 +
                impedance50khzOhm * 0.0415 +
                83.2548)
          : (h * -0.7471 +
                weightKg * 0.9161 +
                age * 0.4184 +
                impedance50khzOhm * 0.0517 +
                54.2267),
      15,
      80,
    );

    final visceralFat = _computeVisceralFat(
      heightCm: h,
      weightKg: weightKg,
      age: age,
      isFemale: isFemale,
    );

    final bodyTypeCode = _classifyS400BodyType(
      sex: profile.sex,
      age: age,
      heightCm: profile.heightCm,
      fatPercent: fatPct,
      muscleMassKg: muscleMass,
    );
    final bodyTypeName = s400BodyTypeLabelsEs[bodyTypeCode] ?? 'En forma';

    final bodyScore = _estimateBodyScore(
      bmi: bmi,
      fatPercent: fatPct,
      visceralFat: visceralFat,
      waterPercent: waterPct,
      sex: profile.sex,
    );

    return BodyCompositionResult(
      bmi: _round1(bmi),
      idealWeightKg: _round1(idealWeight),
      bmrKcalDay: bmr.round(),
      fatPercent: _round1(fatPct),
      fatMassKg: _round1(fatMass),
      muscleMassKg: _round1(muscleMass),
      musclePercent: _round1(musclePct),
      fatFreeMassKg: _round1(fatFreeMass),
      waterPercent: _round1(waterPct),
      waterMassKg: _round1(waterMass),
      boneMassKg: _round2(boneMass),
      bonePercent: _round1(bonePct),
      visceralFat: _round1(visceralFat),
      proteinPercent: _round1(proteinPct),
      proteinMassKg: _round1(proteinMass),
      metabolicAgeYears: metabolicAge.round(),
      bodyTypeCode: bodyTypeCode,
      bodyTypeName: bodyTypeName,
      bodyScore: bodyScore,
    );
  }

  double _computeVisceralFat({
    required double heightCm,
    required double weightKg,
    required int age,
    required bool isFemale,
  }) {
    double vf;
    if (isFemale) {
      if (weightKg > (13 - (heightCm * 0.5)) * -1) {
        final sub2 = ((heightCm * 1.45) + (heightCm * 0.1158) * heightCm) - 120;
        final sub = weightKg * 500 / sub2;
        vf = (sub - 6) + (age * 0.07);
      } else {
        final sub = 0.691 + (heightCm * -0.0048);
        vf =
            (((heightCm * 0.027) - (sub * weightKg)) * -1) + (age * 0.07) - age;
      }
    } else if (heightCm < weightKg * 1.6) {
      final sub = ((heightCm * 0.4) - (heightCm * (heightCm * 0.0826))) * -1;
      vf = ((weightKg * 305) / (sub + 48)) - 2.9 + (age * 0.15);
    } else {
      final sub = 0.765 + heightCm * -0.0015;
      vf = (((heightCm * 0.143) - (weightKg * sub)) * -1) + (age * 0.15) - 5.0;
    }
    return _clamp(vf, 1, 50);
  }

  /// Mapea grasa + masa muscular a los códigos oficiales S400 (`-5..4`).
  int _classifyS400BodyType({
    required Sex sex,
    required int age,
    required int heightCm,
    required double fatPercent,
    required double muscleMassKg,
  }) {
    final isFemale = sex == Sex.female;
    final lowFat = isFemale
        ? (age < 40 ? 21.0 : 22.0)
        : (age < 40 ? 11.0 : 12.0);
    final highFat = isFemale
        ? (age < 40 ? 33.0 : 35.0)
        : (age < 40 ? 21.0 : 23.0);
    final obeseFat = highFat + 6.0;

    final lowMuscle = isFemale
        ? (heightCm >= 160 ? 36.5 : 32.9)
        : (heightCm >= 170 ? 49.4 : 44.0);
    final highMuscle = isFemale
        ? (heightCm >= 160 ? 42.6 : 37.6)
        : (heightCm >= 170 ? 59.5 : 52.5);

    if (fatPercent >= obeseFat) return 4; // Obeso
    if (fatPercent > highFat) {
      if (muscleMassKg >= highMuscle) return 3; // Atlético / corpulento
      if (muscleMassKg < lowMuscle) return -3; // Obesidad oculta
      return 2; // Sobrepeso
    }
    if (fatPercent < lowFat) {
      if (muscleMassKg >= highMuscle) return -2; // Delgado musculoso
      if (muscleMassKg < lowMuscle) return -4; // Bajo peso
      return -5; // Delgado
    }
    // Grasa en rango normal
    if (muscleMassKg >= highMuscle) return 1; // Musculoso
    if (muscleMassKg < lowMuscle) return -1; // Esbelto
    return 0; // En forma
  }

  int _estimateBodyScore({
    required double bmi,
    required double fatPercent,
    required double visceralFat,
    required double waterPercent,
    required Sex sex,
  }) {
    var score = 100.0;
    final idealFat = sex == Sex.female ? 24.0 : 16.0;
    score -= (fatPercent - idealFat).abs() * 1.4;
    if (bmi < 18.5) {
      score -= (18.5 - bmi) * 3.0;
    } else if (bmi > 24.9) {
      score -= (bmi - 24.9) * 2.8;
    }
    if (visceralFat > 9) {
      score -= (visceralFat - 9) * 2.0;
    }
    final minWater = sex == Sex.female ? 45.0 : 55.0;
    if (waterPercent < minWater) {
      score -= (minWater - waterPercent) * 1.0;
    }
    return _clamp(score, 35, 100).round();
  }
}
