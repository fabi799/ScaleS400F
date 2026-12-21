import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class LanSyncCryptoException implements Exception {
  LanSyncCryptoException(this.message, {this.isBadRequest = false});
  final String message;
  final bool isBadRequest;

  @override
  String toString() => 'LanSyncCryptoException: $message';
}

/// Cifrado AEAD `AES-256-GCM` en capa de aplicación + protección anti-replay
/// para **LAN Sync Wi-Fi "Plus"** (ADR-005).
///
/// 100 % Dart puro sobre `pointycastle` (sin certificados X.509 ni OpenSSL).
class LanSyncCrypto {
  LanSyncCrypto({
    this.replayWindow = const Duration(minutes: 5),
    Random? random,
  }) : _random = random ?? Random.secure();

  final Duration replayWindow;
  final Random _random;
  final Map<String, DateTime> _seenNonces = {};

  static final Uint8List _hkdfInfo = Uint8List.fromList(
    utf8.encode('scales400-lan-sync-v1'),
  );
  static final Uint8List _hkdfSalt = Uint8List.fromList(
    utf8.encode('scales400-aead-salt-v1'),
  );

  /// Genera una clave precompartida (PSK) aleatoria de 256 bits en Base64.
  static String generateRandomSecretB64([Random? rng]) {
    final r = rng ?? Random.secure();
    final bytes = Uint8List.fromList(List.generate(32, (_) => r.nextInt(256)));
    return base64Encode(bytes);
  }

  Uint8List _deriveAes256Key(String secretKeyB64) {
    final psk = base64Decode(secretKeyB64);
    if (psk.length < 16) {
      throw LanSyncCryptoException('Clave secreta LAN demasiado corta.');
    }
    final hkdf = HKDFKeyDerivator(SHA256Digest())
      ..init(HkdfParameters(psk, 32, _hkdfSalt, _hkdfInfo));
    final out = Uint8List(32);
    hkdf.deriveKey(null, 0, out, 0);
    return out;
  }

  /// Cifra un JSON en sobre AEAD `AES-256-GCM` con `nonce` de 12B y `AAD`.
  Map<String, dynamic> encryptEnvelope({
    required String deviceId,
    required String secretKeyB64,
    required Map<String, dynamic> payloadJson,
    DateTime? nowUtc,
  }) {
    final key = _deriveAes256Key(secretKeyB64);
    final ts =
        (nowUtc ?? DateTime.now().toUtc()).millisecondsSinceEpoch ~/ 1000;
    final nonce = Uint8List.fromList(
      List.generate(12, (_) => _random.nextInt(256)),
    );
    final aad = Uint8List.fromList(utf8.encode('v1|$deviceId|$ts'));
    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(payloadJson)));

    final cipher = GCMBlockCipher(AESEngine())
      ..init(true, AEADParameters(KeyParameter(key), 128, nonce, aad));
    final ciphertext = cipher.process(plaintext);

    return {
      'v': 1,
      'device_id': deviceId,
      'ts': ts,
      'nonce': base64Encode(nonce),
      'ct': base64Encode(ciphertext),
    };
  }

  /// Verifica ventana temporal, protege frente a replay y descifra el sobre.
  Map<String, dynamic> decryptEnvelope({
    required Map<String, dynamic> envelope,
    required String secretKeyB64,
    DateTime? nowUtc,
  }) {
    final version = (envelope['v'] as num?)?.toInt();
    final deviceId = envelope['device_id'] as String?;
    final ts = (envelope['ts'] as num?)?.toInt();
    final nonceB64 = envelope['nonce'] as String?;
    final ctB64 = envelope['ct'] as String?;

    if (version != 1 ||
        deviceId == null ||
        deviceId.isEmpty ||
        ts == null ||
        nonceB64 == null ||
        ctB64 == null) {
      throw LanSyncCryptoException(
        'Sobre cifrado LAN incompleto o versión inválida.',
        isBadRequest: true,
      );
    }

    final now = nowUtc ?? DateTime.now().toUtc();
    final envelopeTime = DateTime.fromMillisecondsSinceEpoch(
      ts * 1000,
      isUtc: true,
    );
    if (now.difference(envelopeTime).abs() > replayWindow) {
      throw LanSyncCryptoException(
        'Paquete rechazado por ventana anti-replay (reloj desfasado > 5 min).',
      );
    }

    _pruneNonces(now);
    final replayKey = '$deviceId:$nonceB64';
    if (_seenNonces.containsKey(replayKey)) {
      throw LanSyncCryptoException(
        'Paquete duplicado rechazado (anti-replay).',
      );
    }

    final key = _deriveAes256Key(secretKeyB64);
    Uint8List nonce;
    Uint8List ct;
    try {
      nonce = base64Decode(nonceB64);
      ct = base64Decode(ctB64);
    } on FormatException {
      throw LanSyncCryptoException(
        'Base64 inválido en sobre cifrado LAN.',
        isBadRequest: true,
      );
    }
    if (nonce.length != 12) {
      throw LanSyncCryptoException(
        'Nonce AES-GCM inválido (debe tener 12 bytes).',
        isBadRequest: true,
      );
    }
    if (ct.length < 16) {
      throw LanSyncCryptoException(
        'Ciphertext AES-GCM truncado.',
        isBadRequest: true,
      );
    }
    final aad = Uint8List.fromList(utf8.encode('v1|$deviceId|$ts'));

    try {
      final cipher = GCMBlockCipher(AESEngine())
        ..init(false, AEADParameters(KeyParameter(key), 128, nonce, aad));
      final pt = cipher.process(ct);
      final decoded = jsonDecode(utf8.decode(pt));
      if (decoded is! Map<String, dynamic>) {
        throw LanSyncCryptoException(
          'El payload descifrado no es un objeto JSON válido.',
          isBadRequest: true,
        );
      }
      _seenNonces[replayKey] = now;
      return decoded;
    } on InvalidCipherTextException {
      throw LanSyncCryptoException(
        'Autenticación AEAD fallida (clave incorrecta o paquete alterado).',
      );
    } on FormatException {
      throw LanSyncCryptoException(
        'Payload JSON malformado tras descifrado.',
        isBadRequest: true,
      );
    } on ArgumentError {
      throw LanSyncCryptoException(
        'Parámetros criptográficos inválidos en sobre LAN.',
        isBadRequest: true,
      );
    }
  }

  void _pruneNonces(DateTime now) {
    _seenNonces.removeWhere(
      (_, seenAt) => now.difference(seenAt) > replayWindow,
    );
  }
}
