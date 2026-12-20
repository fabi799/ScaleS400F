import 'package:flutter/foundation.dart';

import '../core/logging/diagnostic_logger.dart';
import '../core/security/secure_credentials_store.dart';
import '../domain/body_composition/body_composition_calculator.dart';
import '../domain/transport/mock_scale_transport.dart';
import '../domain/transport/scale_transport.dart';
import 'ble_android/android_ble_s400_transport.dart';
import 'desktop/desktop_no_ble_transport.dart';

/// Registro de plataforma con aislamiento BLE Android-only (ADR-001).
class PlatformRegistry {
  const PlatformRegistry._();

  static bool get isWindowsDesktop =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static String get platformBadge {
    if (isWindowsDesktop) {
      return 'Windows · Centro Analítico (sin BLE)';
    }
    if (isAndroid) {
      return 'Android · Capturador BLE S400';
    }
    return 'Escritorio · Modo Analítico';
  }

  /// Devuelve el transporte activo:
  /// - Simulador activado: [MockScaleTransport] en Android y Windows.
  /// - Android real: [AndroidBleS400Transport].
  /// - Windows producción: [DesktopNoBleTransport] (nunca inicializa BLE).
  static ScaleTransport createTransport({
    required bool useMockSimulator,
    required SecureCredentialsStore credentialsStore,
    required DiagnosticLogger logger,
    required BodyCompositionCalculator calculator,
  }) {
    if (useMockSimulator) {
      return MockScaleTransport(calculator: calculator);
    }
    if (isAndroid) {
      return AndroidBleS400Transport(
        credentialsStore: credentialsStore,
        logger: logger,
        calculator: calculator,
      );
    }
    return DesktopNoBleTransport();
  }
}
