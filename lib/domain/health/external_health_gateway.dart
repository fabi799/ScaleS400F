import '../models/measurement.dart';
import '../models/user_profile.dart';

/// Interfaz desacoplada para integraciones externas de salud (Android Health
/// Connect hoy, futuro Huawei Health Kit REST API opcional).
abstract class ExternalHealthGateway {
  String get gatewayName;
  bool get isSupportedOnPlatform;

  Future<bool> hasPermissions();
  Future<bool> requestPermissions();

  Future<bool> writeMeasurement(Measurement measurement);

  /// Importación puntual histórica (one-time import) desde Health Connect.
  Future<List<Measurement>> readHistoricalMeasurements({
    required UserProfile profile,
    DateTime? sinceUtc,
  });
}
