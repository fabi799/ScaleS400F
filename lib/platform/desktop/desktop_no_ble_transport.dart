import 'dart:async';

import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/scale_transport.dart';

/// Implementación sin pila BLE para Windows PC en modo producción (ADR-001).
///
/// Windows actúa como centro analítico y servidor LAN Sync; la captura BLE
/// directa se realiza exclusivamente desde Android.
class DesktopNoBleTransport implements ScaleTransport {
  final _stateController = StreamController<ScaleConnectionState>.broadcast();

  @override
  String get transportName => 'Windows PC (Sin pila BLE nativa)';

  @override
  bool get isHardwareBleAvailable => false;

  @override
  Stream<ScaleConnectionState> get connectionState => _stateController.stream;

  @override
  Stream<ScaleLiveReading> startLiveWeighIn({
    required UserProfile profile,
    double? referenceWeightKg,
  }) async* {
    throw UnsupportedError(
      'La captura Bluetooth directa solo está disponible en Android. '
      'Usa el Simulador o sincroniza desde Android vía LAN Sync.',
    );
  }

  @override
  Future<Measurement> finalizeWeighIn({
    required UserProfile profile,
    required double finalWeightKg,
    List<String> tags = const [],
    String? note,
  }) {
    throw UnsupportedError(
      'La captura Bluetooth directa solo está disponible en Android.',
    );
  }

  @override
  Future<void> stop() async {
    _stateController.add(ScaleConnectionState.idle);
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }
}
