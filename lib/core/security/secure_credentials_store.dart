import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/ble_protocol/s400_constants.dart';
import 'scale_credentials.dart';

/// Almacenamiento seguro abstracto (Android Keystore / Windows Credential
/// Manager en producción; memoria en tests unitarios).
abstract class SecureCredentialsStore {
  Future<ScaleCredentials> loadScaleCredentials();
  Future<void> saveScaleCredentials(ScaleCredentials credentials);
  Future<void> clearScaleCredentials();
}

class FlutterSecureCredentialsStore implements SecureCredentialsStore {
  FlutterSecureCredentialsStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kMac = 'scales400_mac';
  static const _kBleKey = 'scales400_ble_key';
  static const _kLoginToken = 'scales400_login_token';
  static const _kMode = 'scales400_ble_mode';

  @override
  Future<ScaleCredentials> loadScaleCredentials() async {
    try {
      final mac = await _storage.read(key: _kMac) ?? '';
      final bleKey = await _storage.read(key: _kBleKey) ?? '';
      final loginToken = await _storage.read(key: _kLoginToken) ?? '';
      final mode = await _storage.read(key: _kMode);
      return ScaleCredentials(
        mac: mac,
        bleKey: bleKey,
        loginToken: loginToken,
        captureMode: BleCaptureMode.fromWire(mode),
      );
    } catch (_) {
      return const ScaleCredentials();
    }
  }

  @override
  Future<void> saveScaleCredentials(ScaleCredentials credentials) async {
    final normMac = credentials.mac.trim().isEmpty
        ? ''
        : normalizeMac(credentials.mac);
    final normBleKey = normalizeHex(credentials.bleKey);
    final normToken = normalizeHex(credentials.loginToken);

    await _storage.write(key: _kMac, value: normMac);
    await _storage.write(key: _kBleKey, value: normBleKey);
    await _storage.write(key: _kLoginToken, value: normToken);
    await _storage.write(key: _kMode, value: credentials.captureMode.wire);
  }

  @override
  Future<void> clearScaleCredentials() async {
    await _storage.delete(key: _kMac);
    await _storage.delete(key: _kBleKey);
    await _storage.delete(key: _kLoginToken);
    await _storage.delete(key: _kMode);
  }
}

class InMemoryCredentialsStore implements SecureCredentialsStore {
  ScaleCredentials _current = const ScaleCredentials();

  @override
  Future<ScaleCredentials> loadScaleCredentials() async => _current;

  @override
  Future<void> saveScaleCredentials(ScaleCredentials credentials) async {
    _current = credentials;
  }

  @override
  Future<void> clearScaleCredentials() async {
    _current = const ScaleCredentials();
  }
}
