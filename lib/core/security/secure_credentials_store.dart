import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../../domain/ble_protocol/s400_constants.dart';
import 'scale_credentials.dart';

/// Almacenamiento seguro abstracto (Android Keystore / Windows Credential
/// Manager en producción; memoria en tests unitarios).
abstract class SecureCredentialsStore {
  Future<ScaleCredentials> loadScaleCredentials();
  Future<void> saveScaleCredentials(ScaleCredentials credentials);
  Future<void> clearScaleCredentials();

  Future<String> getOrCreateLocalDeviceId();
  Future<void> saveLanPeerSecret(String peerId, String secretB64);
  Future<String?> loadLanPeerSecret(String peerId);
  Future<void> deleteLanPeerSecret(String peerId);

  Future<String?> loadThemePresetId();
  Future<void> saveThemePresetId(String presetId);
}

class FlutterSecureCredentialsStore implements SecureCredentialsStore {
  FlutterSecureCredentialsStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final _uuid = const Uuid();

  static const _kMac = 'scales400_mac';
  static const _kBleKey = 'scales400_ble_key';
  static const _kLoginToken = 'scales400_login_token';
  static const _kMode = 'scales400_ble_mode';
  static const _kDeviceId = 'scales400_local_device_id';
  static const _kLanSecretPrefix = 'scales400_lan_secret_';
  static const _kThemePreset = 'scales400_theme_preset';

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

  @override
  Future<String> getOrCreateLocalDeviceId() async {
    try {
      final existing = await _storage.read(key: _kDeviceId);
      if (existing != null && existing.isNotEmpty) return existing;
      final generated = _uuid.v4();
      await _storage.write(key: _kDeviceId, value: generated);
      return generated;
    } catch (_) {
      return _uuid.v4();
    }
  }

  @override
  Future<void> saveLanPeerSecret(String peerId, String secretB64) async {
    await _storage.write(key: '$_kLanSecretPrefix$peerId', value: secretB64);
  }

  @override
  Future<String?> loadLanPeerSecret(String peerId) async {
    try {
      return await _storage.read(key: '$_kLanSecretPrefix$peerId');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deleteLanPeerSecret(String peerId) async {
    await _storage.delete(key: '$_kLanSecretPrefix$peerId');
  }

  @override
  Future<String?> loadThemePresetId() async {
    try {
      return await _storage.read(key: _kThemePreset);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveThemePresetId(String presetId) async {
    await _storage.write(key: _kThemePreset, value: presetId);
  }
}

class InMemoryCredentialsStore implements SecureCredentialsStore {
  InMemoryCredentialsStore({String? deviceId})
    : _deviceId = deviceId ?? const Uuid().v4();

  ScaleCredentials _current = const ScaleCredentials();
  final String _deviceId;
  final _lanSecrets = <String, String>{};
  String? _themePresetId;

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

  @override
  Future<String> getOrCreateLocalDeviceId() async => _deviceId;

  @override
  Future<void> saveLanPeerSecret(String peerId, String secretB64) async {
    _lanSecrets[peerId] = secretB64;
  }

  @override
  Future<String?> loadLanPeerSecret(String peerId) async => _lanSecrets[peerId];

  @override
  Future<void> deleteLanPeerSecret(String peerId) async {
    _lanSecrets.remove(peerId);
  }

  @override
  Future<String?> loadThemePresetId() async => _themePresetId;

  @override
  Future<void> saveThemePresetId(String presetId) async {
    _themePresetId = presetId;
  }
}
