import '../models/metric_definition.dart';
import '../models/user_profile.dart';

enum RangeZone {
  low('Bajo'),
  optimal('Óptimo'),
  high('Alto');

  const RangeZone(this.label);
  final String label;
}

class HealthyRangeEvaluation {
  const HealthyRangeEvaluation({
    required this.zone,
    required this.minScale,
    required this.lowMax,
    required this.optimalMax,
    required this.maxScale,
    required this.guidance,
  });

  final RangeZone zone;
  final double minScale;
  final double lowMax;
  final double optimalMax;
  final double maxScale;
  final String guidance;
}

/// Evalúa rangos saludables (Bajo / Óptimo / Alto) personalizados según
/// sexo, edad y altura del perfil.
class HealthyRangeEvaluator {
  const HealthyRangeEvaluator();

  HealthyRangeEvaluation? evaluate({
    required MetricId metricId,
    required double? value,
    required UserProfile profile,
  }) {
    if (value == null) return null;
    final isFemale = profile.sex == Sex.female;
    final age = profile.ageYearsAt();
    final hMeters = profile.heightCm / 100.0;

    return switch (metricId) {
      MetricId.weightKg => _build(
        value: value,
        minScale: 15.0 * hMeters * hMeters,
        lowMax: 18.5 * hMeters * hMeters,
        optimalMax: 24.9 * hMeters * hMeters,
        maxScale: 34.0 * hMeters * hMeters,
        guidance:
            'Rango saludable estimado para tu altura (${profile.heightCm} cm, IMC 18.5–24.9).',
      ),
      MetricId.bmi => _build(
        value: value,
        minScale: 14,
        lowMax: 18.5,
        optimalMax: 24.9,
        maxScale: 35,
        guidance: 'Referencia OMS: 18.5–24.9 se considera normopeso.',
      ),
      MetricId.fatPercent => _build(
        value: value,
        minScale: 5,
        lowMax: isFemale ? (age < 40 ? 21 : 22) : (age < 40 ? 11 : 12),
        optimalMax: isFemale ? (age < 40 ? 31 : 33) : (age < 40 ? 20 : 22),
        maxScale: 45,
        guidance:
            'Umbral ajustado por sexo (${profile.sex.label}) y edad ($age años).',
      ),
      MetricId.waterPercent => _build(
        value: value,
        minScale: 35,
        lowMax: isFemale ? 45 : 55,
        optimalMax: isFemale ? 60 : 65,
        maxScale: 75,
        guidance: 'Una hidratación estable mejora también la precisión de la impedancia.',
      ),
      MetricId.muscleMassKg => _build(
        value: value,
        minScale: 20,
        lowMax: isFemale
            ? (profile.heightCm >= 160 ? 36.5 : 32.9)
            : (profile.heightCm >= 170 ? 49.4 : 44.0),
        optimalMax: isFemale
            ? (profile.heightCm >= 160 ? 45.0 : 40.0)
            : (profile.heightCm >= 170 ? 63.0 : 56.0),
        maxScale: 80,
        guidance: 'Rango orientativo según altura y sexo.',
      ),
      MetricId.visceralFat => _build(
        value: value,
        minScale: 1,
        lowMax: 1,
        optimalMax: 9,
        maxScale: 22,
        guidance:
            'Por debajo de 10 se considera saludable; 10–14 indica vigilancia.',
      ),
      MetricId.boneMassKg => _build(
        value: value,
        minScale: 1.0,
        lowMax: isFemale ? 2.2 : 2.9,
        optimalMax: isFemale ? 3.4 : 4.2,
        maxScale: 5.5,
        guidance:
            'Valores estables a largo plazo reflejan buena densidad ósea.',
      ),
      MetricId.proteinPercent => _build(
        value: value,
        minScale: 8,
        lowMax: 16,
        optimalMax: 20,
        maxScale: 28,
        guidance:
            'Valores entre 16 % y 20 % se asocian a buena reserva proteica.',
      ),
      MetricId.bmrKcalDay => _build(
        value: value,
        minScale: 900,
        lowMax: isFemale ? 1200 : 1500,
        optimalMax: isFemale ? 1800 : 2300,
        maxScale: 3000,
        guidance: 'A mayor masa muscular, mayor metabolismo basal.',
      ),
      MetricId.heartRateBpm => _build(
        value: value,
        minScale: 40,
        lowMax: 55,
        optimalMax: 85,
        maxScale: 120,
        guidance: 'En bipedestación sobre la báscula suele ser 5–12 bpm superior al reposo tumbado.',
      ),
      MetricId.metabolicAgeYears => _build(
        value: value,
        minScale: 15,
        lowMax: 15,
        optimalMax: age.toDouble(),
        maxScale: (age + 20).toDouble().clamp(40, 80),
        guidance:
            'Igual o inferior a tu edad biológica ($age años) indica buena eficiencia metabólica.',
      ),
      MetricId.bodyScore => _build(
        value: value,
        minScale: 40,
        lowMax: 70,
        optimalMax: 100,
        maxScale: 100,
        guidance: 'Puntuación global S400: ≥ 80 representa una composición corporal muy equilibrada.',
      ),
      MetricId.impedance50khzOhm => _build(
        value: value,
        minScale: 300,
        lowMax: 400,
        optimalMax: 600,
        maxScale: 800,
        guidance: 'Impedancia cruda de 50 kHz; menor resistencia suele corresponder a mayor masa magra/agua.',
      ),
      MetricId.impedance250khzOhm => _build(
        value: value,
        minScale: 250,
        lowMax: 350,
        optimalMax: 540,
        maxScale: 750,
        guidance: 'Impedancia cruda de 250 kHz; físicamente siempre inferior a la lectura de 50 kHz.',
      ),
      MetricId.impedanceRatio => _build(
        value: value,
        minScale: 0.75,
        lowMax: 0.84,
        optimalMax: 0.92,
        maxScale: 1.0,
        guidance: 'Relación 250/50 kHz habitual entre 0.84 y 0.92; cambios bruscos reflejan balance hídrico.',
      ),
      _ => null,
    };
  }

  HealthyRangeEvaluation _build({
    required double value,
    required double minScale,
    required double lowMax,
    required double optimalMax,
    required double maxScale,
    required String guidance,
  }) {
    final zone = value < lowMax
        ? RangeZone.low
        : (value <= optimalMax ? RangeZone.optimal : RangeZone.high);
    return HealthyRangeEvaluation(
      zone: zone,
      minScale: minScale,
      lowMax: lowMax,
      optimalMax: optimalMax,
      maxScale: maxScale,
      guidance: guidance,
    );
  }
}
