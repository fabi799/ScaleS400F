import '../../domain/health/external_health_gateway.dart';
import '../../domain/models/measurement.dart';
import '../../domain/models/user_profile.dart';

/// Implementación no-op para Windows PC (Health Connect es exclusivo Android).
class NoopHealthGateway implements ExternalHealthGateway {
  const NoopHealthGateway();

  @override
  String get gatewayName => 'No disponible en Windows (solo Android)';

  @override
  bool get isSupportedOnPlatform => false;

  @override
  Future<bool> hasPermissions() async => false;

  @override
  Future<bool> requestPermissions() async => false;

  @override
  Future<bool> writeMeasurement(Measurement measurement) async => false;

  @override
  Future<List<Measurement>> readHistoricalMeasurements({
    required UserProfile profile,
    DateTime? sinceUtc,
  }) async => const [];
}
