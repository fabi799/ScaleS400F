import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_constants.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_crypto.dart';

void main() {
  test('derives deterministic 64-byte HKDF-SHA256 login session keys', () {
    final token = hexToBytes('00112233445566778899aabb');
    final appRand = Uint8List.fromList(List.generate(16, (i) => i + 1));
    final devRand = Uint8List.fromList(List.generate(16, (i) => 0xF0 - i));

    final keys1 = S400Crypto.deriveLoginKeys(
      loginToken: token,
      appRand: appRand,
      devRand: devRand,
    );
    final keys2 = S400Crypto.deriveLoginKeys(
      loginToken: token,
      appRand: appRand,
      devRand: devRand,
    );

    expect(keys1.devKey.length, 16);
    expect(keys1.appKey.length, 16);
    expect(keys1.devIv.length, 4);
    expect(keys1.appIv.length, 4);
    expect(keys1.devKey, keys2.devKey);
    expect(keys1.appKey, keys2.appKey);
    expect(keys1.devKey, isNot(equals(keys1.appKey)));
  });

  test('round-trips AES-128-CCM (4B tag) and rejects tampered tag', () {
    final key = hexToBytes('0123456789abcdef0123456789abcdef');
    final nonce = hexToBytes('aabbccddeeff112233445566');
    final aad = Uint8List.fromList([0x11]);
    final pt = Uint8List.fromList(utf8.encode('scale-s400-test-payload'));

    final ct = S400Crypto.aesCcmEncrypt(
      key: key,
      nonce: nonce,
      plaintext: pt,
      aad: aad,
      tagLengthBytes: 4,
    );
    expect(ct.length, pt.length + 4);

    final decoded = S400Crypto.aesCcmDecrypt(
      key: key,
      nonce: nonce,
      ciphertextWithTag: ct,
      aad: aad,
      tagLengthBytes: 4,
    );
    expect(decoded, equals(pt));

    // Manipular último byte del tag -> debe devolver null
    final tampered = Uint8List.fromList(ct);
    tampered[tampered.length - 1] ^= 0xFF;
    final bad = S400Crypto.aesCcmDecrypt(
      key: key,
      nonce: nonce,
      ciphertextWithTag: tampered,
      aad: aad,
      tagLengthBytes: 4,
    );
    expect(bad, isNull);
  });

  test('encryptForDevice and decryptCmtp round-trip cleanly', () {
    final token = hexToBytes('00112233445566778899aabb');
    final appRand = Uint8List.fromList(List.filled(16, 0x11));
    final devRand = Uint8List.fromList(List.filled(16, 0x22));
    final keys = S400Crypto.deriveLoginKeys(
      loginToken: token,
      appRand: appRand,
      devRand: devRand,
    );

    // Simular dispositivo cifrando con devKey/devIv para probar decryptCmtp
    final reverseKeys = S400SessionKeys(
      devKey: keys.appKey,
      appKey: keys.devKey,
      devIv: keys.appIv,
      appIv: keys.devIv,
    );
    final pt = Uint8List.fromList(utf8.encode('905,1'));
    final raw = S400Crypto.encryptForDevice(reverseKeys, 7, pt);
    final decrypted = S400Crypto.decryptCmtp(keys, raw);
    expect(decrypted, equals(pt));
  });
}
