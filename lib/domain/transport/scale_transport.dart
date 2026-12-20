import '../models/measurement.dart';
import '../models/user_profile.dart';

enum ScaleConnectionState {
  idle('En espera'),
  checkingPermissions('Verificando permisos'),
  scanning('Buscando Xiaomi S400'),
  connecting('Conectando'),
  authenticating('Autenticando Mi Home v2'),
  liveStreaming('Pesando en vivo'),
  backfilling('Leyendo memoria de báscula'),
  disconnecting('Desconectando'),
  error('Error');

  const ScaleConnectionState(this.label);
  final String label;
}

class ScaleLiveReading {
  const ScaleLiveReading({
    required this.weightKg,
    required this.isStable,
    required this.progress,
    required this.statusMessage,
  });

  final double weightKg;
  final bool isStable;
  final double progress;
  final String statusMessage;
}

/// Interfaz desacoplada de captura de báscula (ADR-001).
///
/// - Android (Fase 2+): `AndroidBleS400Transport` + `MockScaleTransport`.
/// - Windows (todas las fases): `DesktopNoBleTransport` + `MockScaleTransport`.
abstract class ScaleTransport {
  String get transportName;
  bool get isHardwareBleAvailable;
  Stream<ScaleConnectionState> get connectionState;

  /// Emite lecturas en tiempo real durante un pesaje.
  Stream<ScaleLiveReading> startLiveWeighIn({
    required UserProfile profile,
    double? referenceWeightKg,
  });

  /// Genera la medición final estabilizada tras completar un pesaje.
  Future<Measurement> finalizeWeighIn({
    required UserProfile profile,
    required double finalWeightKg,
    List<String> tags = const [],
    String? note,
  });

  Future<void> stop();
  Future<void> dispose();
}
