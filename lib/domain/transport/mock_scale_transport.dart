import 'dart:async';
import 'dart:math' as math;

import 'package:uuid/uuid.dart';

import '../body_composition/body_composition_calculator.dart';
import '../models/measurement.dart';
import '../models/user_profile.dart';
import 'scale_transport.dart';

/// Simulador determinista multiplataforma (Android y Windows) de la Xiaomi S400.
///
/// Genera 12 meses de histórico sintético con recomposición corporal realista
/// y sesiones simuladas en vivo (~3.5 s hasta estabilizar).
class MockScaleTransport implements ScaleTransport {
  MockScaleTransport({
    BodyCompositionCalculator? calculator,
    this.seed = 4002026,
  }) : _calculator = calculator ?? const BodyCompositionCalculator();

  final BodyCompositionCalculator _calculator;
  final int seed;
  final _uuid = const Uuid();
  final _stateController = StreamController<ScaleConnectionState>.broadcast();
  bool _stopped = false;

  @override
  String get transportName => 'Simulador Xiaomi S400 (Mock)';

  @override
  bool get isHardwareBleAvailable => false;

  @override
  Stream<ScaleConnectionState> get connectionState => _stateController.stream;

  /// Genera ~285 mediciones a lo largo de 12 meses con recomposición realista.
  List<Measurement> generate12MonthHistory({
    required UserProfile profile,
    DateTime? endUtc,
  }) {
    final rng = math.Random(seed);
    final end = (endUtc ?? DateTime.now().toUtc());
    const totalDays = 365;
    final measurements = <Measurement>[];

    // Tendencia realista: 82.8 kg -> 76.9 kg, impedancia 50 kHz 508 Ω -> 476 Ω
    const startWeight = 82.8;
    const endWeight = 76.9;
    const startImp50 = 508.0;
    const endImp50 = 476.0;

    for (var dayOffset = totalDays; dayOffset >= 0; dayOffset--) {
      // ~78% de adherencia diaria, siempre incluir últimos 7 días para racha
      if (dayOffset > 7 && rng.nextDouble() > 0.78) continue;

      final progress = (totalDays - dayOffset) / totalDays;
      final baseDate = end.subtract(Duration(days: dayOffset));
      final hour = 7 + (rng.nextDouble() < 0.85 ? 0 : 11);
      final minute = 10 + rng.nextInt(45);
      final measuredAt = DateTime.utc(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        hour,
        minute,
      );

      // Fluctuación diaria de agua + efecto fin de semana
      final weekendBump =
          (measuredAt.weekday == DateTime.sunday ||
              measuredAt.weekday == DateTime.monday)
          ? 0.35
          : 0.0;
      final seasonalWave = math.sin(progress * math.pi * 6) * 0.45;
      final noise = (rng.nextDouble() - 0.5) * 0.7;

      // 3 pesajes atípicos intencionales en el año
      final isOutlier = dayOffset == 180 || dayOffset == 95 || dayOffset == 40;
      final outlierSpike = isOutlier ? 2.6 : 0.0;

      final weight = _round1(
        startWeight +
            (endWeight - startWeight) * progress +
            seasonalWave +
            weekendBump +
            noise +
            outlierSpike,
      );

      final imp50 = _round1(
        startImp50 +
            (endImp50 - startImp50) * progress +
            (rng.nextDouble() - 0.5) * 9.0,
      );
      final ratio = 0.884 + (rng.nextDouble() - 0.5) * 0.018;
      final imp250 = _round1(imp50 * ratio);
      final hr = (67 - (progress * 6) + (rng.nextDouble() - 0.5) * 7).round();

      final comp = _calculator.compute(
        weightKg: weight,
        impedance50khzOhm: imp50,
        profile: profile,
        at: measuredAt,
      );

      final tags = <String>[];
      if (hour < 10) {
        tags.add('Ayunas');
      } else {
        tags.add('Post-comida');
      }
      if (dayOffset % 3 == 0 && hour < 10) {
        tags.add('Post-entreno');
      }

      measurements.add(
        Measurement(
          uuid: _uuid.v4(),
          userId: profile.uuid,
          measuredAtUtc: measuredAt,
          updatedAtUtc: measuredAt,
          sourceDeviceId: 'mock-s400-local',
          captureSource: CaptureSource.mock,
          evaluationSource: EvaluationSource.scaleNative,
          weightKg: weight,
          bmi: comp.bmi,
          fatPercent: comp.fatPercent,
          fatMassKg: comp.fatMassKg,
          muscleMassKg: comp.muscleMassKg,
          musclePercent: comp.musclePercent,
          fatFreeMassKg: comp.fatFreeMassKg,
          waterPercent: comp.waterPercent,
          waterMassKg: comp.waterMassKg,
          boneMassKg: comp.boneMassKg,
          bonePercent: comp.bonePercent,
          visceralFat: comp.visceralFat,
          proteinPercent: comp.proteinPercent,
          proteinMassKg: comp.proteinMassKg,
          bmrKcalDay: comp.bmrKcalDay,
          idealWeightKg: comp.idealWeightKg,
          heartRateBpm: hr.clamp(48, 110),
          metabolicAgeYears: comp.metabolicAgeYears,
          bodyTypeCode: comp.bodyTypeCode,
          bodyTypeName: comp.bodyTypeName,
          bodyScore: comp.bodyScore,
          impedance50khzOhm: imp50,
          impedance250khzOhm: imp250,
          impedanceRatio: _round3(imp250 / imp50),
          isOutlier: isOutlier,
          note: isOutlier ? 'Pesaje atípico tras cena copiosa' : null,
          tags: tags,
          frameCounter: dayOffset % 256,
          deviceTimestamp: measuredAt.millisecondsSinceEpoch ~/ 1000,
        ),
      );
    }

    return measurements;
  }

  @override
  Stream<ScaleLiveReading> startLiveWeighIn({
    required UserProfile profile,
    double? referenceWeightKg,
  }) async* {
    _stopped = false;
    final rng = math.Random();
    final target = _round1(
      (referenceWeightKg ?? 76.9) + (rng.nextDouble() - 0.5) * 0.4,
    );

    _stateController.add(ScaleConnectionState.scanning);
    yield const ScaleLiveReading(
      weightKg: 0.0,
      isStable: false,
      progress: 0.08,
      statusMessage: 'Detectando Xiaomi S400 (simulador)...',
    );
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (_stopped) return;

    _stateController.add(ScaleConnectionState.liveStreaming);
    const steps = 12;
    for (var i = 1; i <= steps; i++) {
      if (_stopped) return;
      final frac = i / steps;
      final wobble = (1.0 - frac) * (rng.nextDouble() - 0.5) * 2.4;
      final current = _round1(
        i < 3 ? target * (0.65 + 0.15 * i) : target + wobble,
      );
      final isStable = i == steps;
      yield ScaleLiveReading(
        weightKg: isStable ? target : current,
        isStable: isStable,
        progress: 0.15 + 0.85 * frac,
        statusMessage: isStable
            ? 'Peso estabilizado · Midiendo bioimpedancia 50/250 kHz'
            : 'Estabilizando peso...',
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    _stateController.add(ScaleConnectionState.idle);
  }

  @override
  Future<Measurement> finalizeWeighIn({
    required UserProfile profile,
    required double finalWeightKg,
    List<String> tags = const [],
    String? note,
  }) async {
    final rng = math.Random();
    final now = DateTime.now().toUtc();
    final imp50 = _round1(476.0 + (rng.nextDouble() - 0.5) * 8.0);
    final imp250 = _round1(imp50 * (0.885 + (rng.nextDouble() - 0.5) * 0.014));
    final hr = 61 + rng.nextInt(9);

    final comp = _calculator.compute(
      weightKg: finalWeightKg,
      impedance50khzOhm: imp50,
      profile: profile,
      at: now,
    );

    return Measurement(
      uuid: _uuid.v4(),
      userId: profile.uuid,
      measuredAtUtc: now,
      updatedAtUtc: now,
      sourceDeviceId: 'mock-s400-local',
      captureSource: CaptureSource.mock,
      evaluationSource: EvaluationSource.scaleNative,
      weightKg: finalWeightKg,
      bmi: comp.bmi,
      fatPercent: comp.fatPercent,
      fatMassKg: comp.fatMassKg,
      muscleMassKg: comp.muscleMassKg,
      musclePercent: comp.musclePercent,
      fatFreeMassKg: comp.fatFreeMassKg,
      waterPercent: comp.waterPercent,
      waterMassKg: comp.waterMassKg,
      boneMassKg: comp.boneMassKg,
      bonePercent: comp.bonePercent,
      visceralFat: comp.visceralFat,
      proteinPercent: comp.proteinPercent,
      proteinMassKg: comp.proteinMassKg,
      bmrKcalDay: comp.bmrKcalDay,
      idealWeightKg: comp.idealWeightKg,
      heartRateBpm: hr,
      metabolicAgeYears: comp.metabolicAgeYears,
      bodyTypeCode: comp.bodyTypeCode,
      bodyTypeName: comp.bodyTypeName,
      bodyScore: comp.bodyScore,
      impedance50khzOhm: imp50,
      impedance250khzOhm: imp250,
      impedanceRatio: _round3(imp250 / imp50),
      tags: tags,
      note: note,
      deviceTimestamp: now.millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    _stateController.add(ScaleConnectionState.idle);
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;
  static double _round3(double v) => (v * 1000).roundToDouble() / 1000;
}
