import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/body_composition/body_composition_calculator.dart';
import 'package:scale_s400_local/domain/body_composition/healthy_ranges.dart';
import 'package:scale_s400_local/domain/models/metric_definition.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';

void main() {
  const calculator = BodyCompositionCalculator();
  const evaluator = HealthyRangeEvaluator();

  final maleProfile = UserProfile(
    uuid: 'u-male',
    name: 'Test Male',
    sex: Sex.male,
    birthDate: DateTime.utc(1991, 5, 10),
    heightCm: 180,
    updatedAtUtc: DateTime.utc(2026, 12, 20),
  );

  final femaleProfile = UserProfile(
    uuid: 'u-female',
    name: 'Test Female',
    sex: Sex.female,
    birthDate: DateTime.utc(1994, 8, 20),
    heightCm: 165,
    updatedAtUtc: DateTime.utc(2026, 12, 20),
  );

  test('computes realistic body composition for male profile', () {
    final result = calculator.compute(
      weightKg: 78.0,
      impedance50khzOhm: 485.0,
      profile: maleProfile,
      at: DateTime.utc(2026, 12, 20),
    );

    expect(result.bmi, closeTo(24.1, 0.1));
    expect(result.fatPercent, inInclusiveRange(10.0, 28.0));
    expect(result.waterPercent, inInclusiveRange(45.0, 70.0));
    expect(result.muscleMassKg, inInclusiveRange(45.0, 68.0));
    expect(result.boneMassKg, inInclusiveRange(2.0, 5.0));
    expect(result.bmrKcalDay, inInclusiveRange(1400, 2400));
    expect(result.bodyTypeCode, inInclusiveRange(-5, 4));
    expect(result.bodyScore, inInclusiveRange(40, 100));
  });

  test('computes realistic body composition for female profile', () {
    final result = calculator.compute(
      weightKg: 60.0,
      impedance50khzOhm: 540.0,
      profile: femaleProfile,
      at: DateTime.utc(2026, 12, 20),
    );

    expect(result.bmi, closeTo(22.0, 0.1));
    expect(result.fatPercent, inInclusiveRange(18.0, 36.0));
    expect(result.idealWeightKg, closeTo(57.0, 0.5));
  });

  test('evaluates healthy ranges correctly for BMI and impedance ratio', () {
    final bmiOpt = evaluator.evaluate(
      metricId: MetricId.bmi,
      value: 22.4,
      profile: maleProfile,
    );
    expect(bmiOpt?.zone, RangeZone.optimal);

    final bmiHigh = evaluator.evaluate(
      metricId: MetricId.bmi,
      value: 29.0,
      profile: maleProfile,
    );
    expect(bmiHigh?.zone, RangeZone.high);

    final ratioOpt = evaluator.evaluate(
      metricId: MetricId.impedanceRatio,
      value: 0.885,
      profile: maleProfile,
    );
    expect(ratioOpt?.zone, RangeZone.optimal);
  });
}
