import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/sync/lan_sync_crypto.dart';
import 'package:scale_s400_local/domain/sync/sync_models.dart';

void main() {
  test('round-trips AES-256-GCM envelope and rejects replay & tampering', () {
    final crypto = LanSyncCrypto();
    final secret = LanSyncCrypto.generateRandomSecretB64();
    final now = DateTime.utc(2026, 12, 20, 10, 0, 0);

    final envelope = crypto.encryptEnvelope(
      deviceId: 'android-1',
      secretKeyB64: secret,
      payloadJson: {'hello': 's400', 'weight': 76.4},
      nowUtc: now,
    );

    final decoded = crypto.decryptEnvelope(
      envelope: envelope,
      secretKeyB64: secret,
      nowUtc: now.add(const Duration(seconds: 5)),
    );
    expect(decoded['hello'], 's400');
    expect(decoded['weight'], 76.4);

    // Anti-replay: mismo sobre repetido debe fallar
    expect(
      () => crypto.decryptEnvelope(
        envelope: envelope,
        secretKeyB64: secret,
        nowUtc: now.add(const Duration(seconds: 10)),
      ),
      throwsA(isA<LanSyncCryptoException>()),
    );

    // Timestamp fuera de ventana (> 5 min) debe fallar
    final oldEnvelope = crypto.encryptEnvelope(
      deviceId: 'android-1',
      secretKeyB64: secret,
      payloadJson: {'old': true},
      nowUtc: now.subtract(const Duration(minutes: 10)),
    );
    expect(
      () => crypto.decryptEnvelope(
        envelope: oldEnvelope,
        secretKeyB64: secret,
        nowUtc: now,
      ),
      throwsA(isA<LanSyncCryptoException>()),
    );

    // Clave distinta debe fallar autenticación AEAD
    final wrongSecret = LanSyncCrypto.generateRandomSecretB64();
    final freshEnvelope = crypto.encryptEnvelope(
      deviceId: 'android-1',
      secretKeyB64: secret,
      payloadJson: {'secret': 42},
      nowUtc: now,
    );
    expect(
      () => crypto.decryptEnvelope(
        envelope: freshEnvelope,
        secretKeyB64: wrongSecret,
        nowUtc: now,
      ),
      throwsA(isA<LanSyncCryptoException>()),
    );
  });

  test('encodes and decodes QR pairing URI cleanly', () {
    final secret = LanSyncCrypto.generateRandomSecretB64();
    final original = LanPairingPayload(
      peerDeviceId: 'win-pc-1',
      displayName: 'DESKTOP-S400',
      host: '192.168.1.42',
      port: 41401,
      secretKeyB64: secret,
    );

    final uri = original.toPairingUri();
    expect(uri, startsWith('scales400sync://pair?data='));

    final parsed = LanPairingPayload.tryParseUri(uri);
    expect(parsed, isNotNull);
    expect(parsed!.peerDeviceId, 'win-pc-1');
    expect(parsed.host, '192.168.1.42');
    expect(parsed.port, 41401);
    expect(parsed.secretKeyB64, secret);
  });
}
