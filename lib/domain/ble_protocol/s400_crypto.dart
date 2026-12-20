import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import 's400_constants.dart';

/// Claves de sesión derivadas durante el handshake Mi Home v2.
class S400SessionKeys {
  const S400SessionKeys({
    required this.devKey,
    required this.appKey,
    required this.devIv,
    required this.appIv,
  });

  final Uint8List devKey; // 16 bytes (báscula -> app)
  final Uint8List appKey; // 16 bytes (app -> báscula)
  final Uint8List devIv; // 4 bytes
  final Uint8List appIv; // 4 bytes
}

/// Criptografía BLE Xiaomi S400 en 100 % Dart puro (`pointycastle`).
class S400Crypto {
  const S400Crypto._();

  static final Uint8List _loginInfo = Uint8List.fromList(
    utf8.encode('mible-login-info'),
  );

  /// Deriva 64 bytes mediante HKDF-SHA256 desde `login_token` (12B) +
  /// `salt = appRand(16B) || devRand(16B)` + `info = "mible-login-info"`.
  static S400SessionKeys deriveLoginKeys({
    required Uint8List loginToken,
    required Uint8List appRand,
    required Uint8List devRand,
  }) {
    if (loginToken.length != 12) {
      throw ArgumentError(
        'loginToken debe tener 12 bytes, recibidos: ${loginToken.length}',
      );
    }
    if (appRand.length != 16 || devRand.length != 16) {
      throw ArgumentError('appRand y devRand deben tener 16 bytes cada uno');
    }

    final salt = concatBytes([appRand, devRand]);
    final hkdf = HKDFKeyDerivator(SHA256Digest())
      ..init(HkdfParameters(loginToken, 64, salt, _loginInfo));

    final derived = Uint8List(64);
    hkdf.deriveKey(null, 0, derived, 0);

    return S400SessionKeys(
      devKey: Uint8List.fromList(derived.sublist(0, 16)),
      appKey: Uint8List.fromList(derived.sublist(16, 32)),
      devIv: Uint8List.fromList(derived.sublist(32, 36)),
      appIv: Uint8List.fromList(derived.sublist(36, 40)),
    );
  }

  /// Calcula HMAC-SHA256 (32 bytes).
  static Uint8List hmacSha256(Uint8List key, Uint8List data) {
    final mac = HMac(SHA256Digest(), 64)..init(KeyParameter(key));
    return mac.process(data);
  }

  /// Cifra con AES-128-CCM devolviendo `ciphertext || tag`.
  static Uint8List aesCcmEncrypt({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List plaintext,
    Uint8List? aad,
    int tagLengthBytes = 4,
  }) {
    final cipher = CCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(
          KeyParameter(key),
          tagLengthBytes * 8,
          nonce,
          aad ?? Uint8List(0),
        ),
      );
    return cipher.process(plaintext);
  }

  /// Descifra con AES-128-CCM (`ciphertextWithTag = ciphertext || tag`).
  /// Devuelve `null` si el tag de autenticación no es válido.
  static Uint8List? aesCcmDecrypt({
    required Uint8List key,
    required Uint8List nonce,
    required Uint8List ciphertextWithTag,
    Uint8List? aad,
    int tagLengthBytes = 4,
  }) {
    if (ciphertextWithTag.length < tagLengthBytes) return null;
    try {
      final cipher = CCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(
            KeyParameter(key),
            tagLengthBytes * 8,
            nonce,
            aad ?? Uint8List(0),
          ),
        );
      return cipher.process(ciphertextWithTag);
    } on InvalidCipherTextException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Descifra un mensaje recibido por CMTP (`0x1b`):
  /// `[iter_LE_2B][ciphertext_with_4B_tag]`,
  /// `nonce = devIv(4) || 00 00 00 00 || iter_LE(2) || 00 00`.
  static Uint8List? decryptCmtp(S400SessionKeys keys, Uint8List raw) {
    if (raw.length < 6) return null;
    final iterBytes = raw.sublist(0, 2);
    final ctWithTag = raw.sublist(2);
    final nonce = concatBytes([
      keys.devIv,
      Uint8List(4),
      iterBytes,
      Uint8List(2),
    ]);
    return aesCcmDecrypt(
      key: keys.devKey,
      nonce: nonce,
      ciphertextWithTag: ctWithTag,
      tagLengthBytes: 4,
    );
  }

  /// Cifra un comando para enviar a la báscula por VEND1A (`0x1a`):
  /// devuelve `[iter_LE_2B][ciphertext_with_4B_tag]`.
  static Uint8List encryptForDevice(
    S400SessionKeys keys,
    int iterCounter,
    Uint8List plaintext,
  ) {
    final iterBytes = Uint8List.fromList([
      iterCounter & 0xFF,
      (iterCounter >> 8) & 0xFF,
    ]);
    final nonce = concatBytes([
      keys.appIv,
      Uint8List(4),
      iterBytes,
      Uint8List(2),
    ]);
    final ctWithTag = aesCcmEncrypt(
      key: keys.appKey,
      nonce: nonce,
      plaintext: plaintext,
      tagLengthBytes: 4,
    );
    return concatBytes([iterBytes, ctWithTag]);
  }
}
