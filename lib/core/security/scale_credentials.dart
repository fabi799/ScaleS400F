import '../../domain/ble_protocol/s400_constants.dart';

enum BleCaptureMode {
  afterWeighIn(
    'after_weigh_in',
    'After-Weigh-In + Pasivo (Recomendado)',
    'Escucha sin conexión durante el pesaje y descarga al terminar la evaluación '
        'nativa completa de la S400 (sin peso en tiempo real; usa Live GATT para verlo en directo).',
  ),
  liveGatt(
    'live_gatt',
    'Live GATT Continuo + Backfill',
    'Conecta antes de pesarte para streaming cada ~0.3 s + impedancias '
        '50/250 kHz con fórmulas locales, más backfill de pesajes previos.',
  ),
  passiveOnly(
    'passive_only',
    'Solo Pasivo 0xFE95 (Nivel 1)',
    'Solo requiere MAC + ble_key. Escucha anuncios cifrados sin conexión GATT '
        'y estima la composición corporal en local.',
  );

  const BleCaptureMode(this.wire, this.title, this.description);

  final String wire;
  final String title;
  final String description;

  static BleCaptureMode fromWire(String? raw) {
    return BleCaptureMode.values.firstWhere(
      (e) => e.wire == raw,
      orElse: () => BleCaptureMode.afterWeighIn,
    );
  }
}

class ScaleCredentials {
  const ScaleCredentials({
    this.mac = '',
    this.bleKey = '',
    this.loginToken = '',
    this.captureMode = BleCaptureMode.afterWeighIn,
  });

  final String mac;
  final String bleKey;
  final String loginToken;
  final BleCaptureMode captureMode;

  bool get hasValidMac => isValidMac(mac);
  bool get hasValidBleKey => isValidBleKey(bleKey);
  bool get hasValidLoginToken => isValidLoginToken(loginToken);

  bool get isReadyForSelectedMode {
    if (!hasValidMac) return false;
    return switch (captureMode) {
      BleCaptureMode.afterWeighIn => hasValidLoginToken,
      BleCaptureMode.liveGatt => hasValidLoginToken,
      BleCaptureMode.passiveOnly => hasValidBleKey,
    };
  }

  String get maskedMac {
    if (!hasValidMac) return 'Sin configurar';
    final norm = normalizeMac(mac);
    return '${norm.substring(0, 5)}:**:**:**:${norm.substring(15)}';
  }

  ScaleCredentials copyWith({
    String? mac,
    String? bleKey,
    String? loginToken,
    BleCaptureMode? captureMode,
  }) {
    return ScaleCredentials(
      mac: mac ?? this.mac,
      bleKey: bleKey ?? this.bleKey,
      loginToken: loginToken ?? this.loginToken,
      captureMode: captureMode ?? this.captureMode,
    );
  }
}
