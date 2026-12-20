import 'package:flutter/foundation.dart';

import '../domain/transport/mock_scale_transport.dart';
import '../domain/transport/scale_transport.dart';
import 'desktop/desktop_no_ble_transport.dart';

/// Registro de plataforma sin dependencias BLE nativas en Windows (ADR-001).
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
      return 'Android · Capturador S400 (BLE en Fase 2)';
    }
    return 'Escritorio · Modo Analítico';
  }

  /// Devuelve el transporte activo. En Fase 1 el simulador está operativo en
  /// Android y Windows; en Windows producción sin simulador se usa
  /// [DesktopNoBleTransport].
  static ScaleTransport createTransport({required bool useMockSimulator}) {
    if (useMockSimulator) {
      return MockScaleTransport();
    }
    if (isWindowsDesktop) {
      return DesktopNoBleTransport();
    }
    // En Fase 2 aquí se registrará AndroidBleS400Transport solo en Android.
    return MockScaleTransport();
  }
}
