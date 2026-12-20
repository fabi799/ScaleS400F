import 'measurement.dart';

enum MetricCategory {
  primary('Métricas principales'),
  s400Native('Evaluación nativa S400'),
  rawSensors('Sensores crudos');

  const MetricCategory(this.label);
  final String label;
}

enum MetricId {
  weightKg,
  fatPercent,
  fatMassKg,
  muscleMassKg,
  fatFreeMassKg,
  waterPercent,
  visceralFat,
  boneMassKg,
  proteinPercent,
  bmrKcalDay,
  bmi,
  heartRateBpm,
  metabolicAgeYears,
  bodyType,
  bodyScore,
  impedance50khzOhm,
  impedance250khzOhm,
  impedanceRatio,
}

class MetricDefinition {
  const MetricDefinition({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.unit,
    required this.decimals,
    required this.category,
    required this.description,
    required this.extractValue,
    this.formatCustom,
  });

  final MetricId id;
  final String title;
  final String shortTitle;
  final String unit;
  final int decimals;
  final MetricCategory category;
  final String description;
  final double? Function(Measurement m) extractValue;
  final String? Function(Measurement m)? formatCustom;

  String formatValue(Measurement m) {
    if (formatCustom != null) {
      final custom = formatCustom!(m);
      if (custom != null) return custom;
    }
    final v = extractValue(m);
    if (v == null) return '—';
    final formatted = v.toStringAsFixed(decimals);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }
}

/// Mapeo oficial de `body_type_code` de la Xiaomi S400 (plugin Xiaomi Home v31).
const Map<int, String> s400BodyTypeLabelsEs = {
  -5: 'Delgado',
  -4: 'Bajo peso',
  -3: 'Obesidad oculta',
  -2: 'Delgado musculoso',
  -1: 'Esbelto',
  0: 'En forma',
  1: 'Musculoso',
  2: 'Sobrepeso',
  3: 'Atlético',
  4: 'Obeso',
};

final List<MetricDefinition> allMetricDefinitions = [
  MetricDefinition(
    id: MetricId.weightKg,
    title: 'Peso',
    shortTitle: 'Peso',
    unit: 'kg',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Masa corporal total medida por la báscula. Evalúa su tendencia junto con la media móvil de 7 días.',
    extractValue: (m) => m.weightKg,
  ),
  MetricDefinition(
    id: MetricId.fatPercent,
    title: 'Grasa Corporal',
    shortTitle: '% Grasa',
    unit: '%',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Porcentaje de tejido adiposo respecto al peso total, estimado por bioimpedancia dual.',
    extractValue: (m) => m.fatPercent,
  ),
  MetricDefinition(
    id: MetricId.fatMassKg,
    title: 'Masa Grasa',
    shortTitle: 'Masa grasa',
    unit: 'kg',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Peso absoluto de tejido adiposo corporal en kilogramos.',
    extractValue: (m) => m.fatMassKg,
  ),
  MetricDefinition(
    id: MetricId.muscleMassKg,
    title: 'Masa Muscular',
    shortTitle: 'Músculo',
    unit: 'kg',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Peso estimado del músculo esquelético y liso, clave para fuerza y metabolismo basal.',
    extractValue: (m) => m.muscleMassKg,
  ),
  MetricDefinition(
    id: MetricId.fatFreeMassKg,
    title: 'Masa Magra',
    shortTitle: 'Masa magra',
    unit: 'kg',
    decimals: 1,
    category: MetricCategory.primary,
    description:
        'Peso corporal excluyendo la grasa (músculo, agua, huesos y órganos).',
    extractValue: (m) => m.fatFreeMassKg,
  ),
  MetricDefinition(
    id: MetricId.waterPercent,
    title: 'Agua Corporal',
    shortTitle: 'Agua',
    unit: '%',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Porcentaje total de agua en el organismo. Fluctúa a diario por hidratación, sodio y entrenamiento.',
    extractValue: (m) => m.waterPercent,
  ),
  MetricDefinition(
    id: MetricId.visceralFat,
    title: 'Grasa Visceral',
    shortTitle: 'Visceral',
    unit: '',
    decimals: 0,
    category: MetricCategory.primary,
    description: 'Índice de grasa profunda alrededor de los órganos abdominales. Valores < 10 son óptimos.',
    extractValue: (m) => m.visceralFat,
  ),
  MetricDefinition(
    id: MetricId.boneMassKg,
    title: 'Masa Ósea',
    shortTitle: 'Hueso',
    unit: 'kg',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Estimación del contenido mineral óseo total del esqueleto.',
    extractValue: (m) => m.boneMassKg,
  ),
  MetricDefinition(
    id: MetricId.proteinPercent,
    title: 'Proteína',
    shortTitle: 'Proteína',
    unit: '%',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Proporción de proteína estructural del organismo, estrechamente ligada a la masa muscular.',
    extractValue: (m) => m.proteinPercent,
  ),
  MetricDefinition(
    id: MetricId.bmrKcalDay,
    title: 'Metabolismo Basal (TMB)',
    shortTitle: 'TMB',
    unit: 'kcal',
    decimals: 0,
    category: MetricCategory.primary,
    description: 'Gasto calórico diario estimado en reposo absoluto para mantener funciones vitales.',
    extractValue: (m) => m.bmrKcalDay?.toDouble(),
  ),
  MetricDefinition(
    id: MetricId.bmi,
    title: 'Índice de Masa Corporal',
    shortTitle: 'IMC',
    unit: '',
    decimals: 1,
    category: MetricCategory.primary,
    description: 'Relación peso/altura² (kg/m²). Referencia general que debe interpretarse junto al % de grasa.',
    extractValue: (m) => m.bmi,
  ),
  MetricDefinition(
    id: MetricId.heartRateBpm,
    title: 'Frecuencia Cardíaca',
    shortTitle: 'FC',
    unit: 'bpm',
    decimals: 0,
    category: MetricCategory.primary,
    description: 'Pulso medido en bipedestación a través de los electrodos de la báscula S400.',
    extractValue: (m) => m.heartRateBpm?.toDouble(),
  ),
  MetricDefinition(
    id: MetricId.metabolicAgeYears,
    title: 'Edad Metabólica',
    shortTitle: 'Edad metab.',
    unit: 'años',
    decimals: 0,
    category: MetricCategory.s400Native,
    description:
        'Comparativa entre tu TMB y el promedio esperado por edad biológica.',
    extractValue: (m) => m.metabolicAgeYears?.toDouble(),
  ),
  MetricDefinition(
    id: MetricId.bodyType,
    title: 'Tipo Corporal',
    shortTitle: 'Body Type',
    unit: '',
    decimals: 0,
    category: MetricCategory.s400Native,
    description: 'Clasificación matricial S400 combinando porcentaje de grasa y desarrollo muscular.',
    extractValue: (m) => m.bodyTypeCode?.toDouble(),
    formatCustom: (m) {
      if (m.bodyTypeCode != null &&
          s400BodyTypeLabelsEs.containsKey(m.bodyTypeCode)) {
        return s400BodyTypeLabelsEs[m.bodyTypeCode]!;
      }
      return m.bodyTypeName;
    },
  ),
  MetricDefinition(
    id: MetricId.bodyScore,
    title: 'Puntuación Corporal',
    shortTitle: 'Body Score',
    unit: '/100',
    decimals: 0,
    category: MetricCategory.s400Native,
    description:
        'Índice global 0–100 de composición corporal calculado por la S400.',
    extractValue: (m) => m.bodyScore?.toDouble(),
  ),
  MetricDefinition(
    id: MetricId.impedance50khzOhm,
    title: 'Impedancia 50 kHz',
    shortTitle: 'Imp. 50 kHz',
    unit: 'Ω',
    decimals: 1,
    category: MetricCategory.rawSensors,
    description: 'Resistencia bioeléctrica a baja frecuencia (50 kHz, circula principalmente por fluido extracelular).',
    extractValue: (m) => m.impedance50khzOhm,
  ),
  MetricDefinition(
    id: MetricId.impedance250khzOhm,
    title: 'Impedancia 250 kHz',
    shortTitle: 'Imp. 250 kHz',
    unit: 'Ω',
    decimals: 1,
    category: MetricCategory.rawSensors,
    description: 'Resistencia bioeléctrica a alta frecuencia (250 kHz, atraviesa membranas celulares: agua intra + extracelular).',
    extractValue: (m) => m.impedance250khzOhm,
  ),
  MetricDefinition(
    id: MetricId.impedanceRatio,
    title: 'Ratio 250 / 50 kHz',
    shortTitle: 'Ratio Imp.',
    unit: '',
    decimals: 3,
    category: MetricCategory.rawSensors,
    description: 'Cociente entre impedancia de 250 kHz y 50 kHz; proxy del balance hídrico intra/extracelular.',
    extractValue: (m) => m.computedImpedanceRatio,
  ),
];

MetricDefinition metricDefinitionById(MetricId id) {
  return allMetricDefinitions.firstWhere((d) => d.id == id);
}
