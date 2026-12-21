import '../models/measurement.dart';

/// Rastrea anuncios pasivos `0xFE95` en modo *After-Weigh-In* evitando
/// conexiones GATT prematuras ante el primer paquete idle observado.
class AfterWeighInTriggerTracker {
  int? _baselineCounter;
  int? _lastCounter;
  DateTime? _lastWeighInChangeAt;
  bool _weighInDetected = false;

  bool get weighInDetected => _weighInDetected;
  int? get baselineCounter => _baselineCounter;
  int? get lastCounter => _lastCounter;
  DateTime? get lastWeighInChangeAt => _lastWeighInChangeAt;

  void reset() {
    _baselineCounter = null;
    _lastCounter = null;
    _lastWeighInChangeAt = null;
    _weighInDetected = false;
  }

  /// Registra un anuncio de la báscula:
  /// - El primer `frameCounter` se almacena solo como línea base (no dispara GATT).
  /// - Solo un cambio real de `frameCounter` respecto a la línea base o una
  ///   trama `0x6E16` con peso > 0 arma la ventana de espera `afterWeighInDelay`.
  void observeAdvertisement({
    required int? frameCounter,
    double? decodedWeightKg,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();

    if (decodedWeightKg != null && decodedWeightKg > 0) {
      _weighInDetected = true;
      _lastWeighInChangeAt = ts;
    }

    if (frameCounter != null) {
      if (_baselineCounter == null) {
        _baselineCounter = frameCounter;
        _lastCounter = frameCounter;
      } else if (frameCounter != _lastCounter) {
        _lastCounter = frameCounter;
        _weighInDetected = true;
        _lastWeighInChangeAt = ts;
      }
    }
  }

  bool isReadyForGattRead(Duration delay, {DateTime? now}) {
    final changedAt = _lastWeighInChangeAt;
    if (!_weighInDetected || changedAt == null) return false;
    return (now ?? DateTime.now()).difference(changedAt) >= delay;
  }
}

/// Separa el registro correspondiente al pesaje en curso (ventana `±120 s`)
/// del resto de registros almacenados en memoria interna de la S400 para no
/// descartar pesajes offline previos ni devolver uno antiguo como actual.
({Measurement? current, List<Measurement> extraBackfill})
splitCurrentAndBackfillRecords({
  required List<Measurement> records,
  required DateTime referenceUtc,
  Duration window = const Duration(seconds: 120),
}) {
  if (records.isEmpty) {
    return (current: null, extraBackfill: const []);
  }

  final sorted = List<Measurement>.from(records)
    ..sort((a, b) => a.measuredAtUtc.compareTo(b.measuredAtUtc));

  final candidates = sorted
      .where((r) => r.measuredAtUtc.difference(referenceUtc).abs() <= window)
      .toList();

  if (candidates.isEmpty) {
    return (current: null, extraBackfill: sorted);
  }

  final current = candidates.last;
  final extra = sorted.where((r) => r.uuid != current.uuid).toList();
  return (current: current, extraBackfill: extra);
}
