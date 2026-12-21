import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/security/secure_credentials_store.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../domain/sync/deterministic_merge_engine.dart';
import '../../domain/sync/lan_sync_crypto.dart';
import '../../domain/sync/sync_models.dart';

/// Servidor local HTTP + responder UDP Broadcast para **LAN Sync Wi-Fi "Plus"**
/// (Windows PC, puerto TCP fijo `41401` y UDP discovery `41400`, ADR-005).
class LanSyncServer {
  LanSyncServer({
    required this.repository,
    required this.credentialsStore,
    required this.logger,
    this.defaultPort = 41401,
    this.discoveryUdpPort = 41400,
    this.maxBodyBytes = defaultMaxBodyBytes,
    LanSyncCrypto? crypto,
    DeterministicMergeEngine? mergeEngine,
  }) : _crypto = crypto ?? LanSyncCrypto(),
       _mergeEngine = mergeEngine ?? const DeterministicMergeEngine();

  static const int defaultMaxBodyBytes = 10 * 1024 * 1024; // 10 MB
  static const String discoveryProbeToken = 'DISCOVER_SCALES400_V1';
  static const String serverSecretKeySlot = '__lan_server_psk__';

  final MeasurementRepository repository;
  final SecureCredentialsStore credentialsStore;
  final DiagnosticLogger logger;
  final int defaultPort;
  final int discoveryUdpPort;
  final int maxBodyBytes;
  final LanSyncCrypto _crypto;
  final DeterministicMergeEngine _mergeEngine;

  HttpServer? _httpServer;
  RawDatagramSocket? _udpSocket;
  String? _deviceId;
  String? _activeSecretB64;

  bool get isRunning => _httpServer != null;
  int get boundPort => _httpServer?.port ?? defaultPort;
  String? get deviceId => _deviceId;

  Future<String> getOrCreateServerSecret() async {
    if (_activeSecretB64 != null) return _activeSecretB64!;
    final saved = await credentialsStore.loadLanPeerSecret(serverSecretKeySlot);
    if (saved != null && saved.isNotEmpty) {
      _activeSecretB64 = saved;
      return saved;
    }
    final fresh = LanSyncCrypto.generateRandomSecretB64();
    await credentialsStore.saveLanPeerSecret(serverSecretKeySlot, fresh);
    _activeSecretB64 = fresh;
    return fresh;
  }

  Future<String> rotateServerSecret() async {
    final fresh = LanSyncCrypto.generateRandomSecretB64();
    await credentialsStore.saveLanPeerSecret(serverSecretKeySlot, fresh);
    _activeSecretB64 = fresh;
    logger.info(
      'Sync',
      'Clave secreta LAN Sync rotada (re-escanear QR en Android).',
    );
    return fresh;
  }

  Future<void> start({
    InternetAddress? bindAddress,
    int? port,
    bool enableUdpDiscovery = true,
  }) async {
    if (_httpServer != null) return;

    _deviceId = await credentialsStore.getOrCreateLocalDeviceId();
    await getOrCreateServerSecret();

    final addr = bindAddress ?? InternetAddress.anyIPv4;
    final targetPort = port ?? defaultPort;
    _httpServer = await HttpServer.bind(addr, targetPort, shared: true);
    _httpServer!.listen(_handleRequest);

    if (enableUdpDiscovery) {
      await _startUdpResponder();
    }

    logger.info(
      'Sync',
      'Servidor LAN Sync iniciado en ${addr.address}:${_httpServer!.port} (UDP discovery: $enableUdpDiscovery)',
    );
  }

  Future<void> _startUdpResponder() async {
    try {
      _udpSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        discoveryUdpPort,
        reuseAddress: true,
      );
      _udpSocket!.broadcastEnabled = true;
      _udpSocket!.listen((event) {
        if (event != RawSocketEvent.read) return;
        final dg = _udpSocket!.receive();
        if (dg == null) return;
        final msg = utf8.decode(dg.data, allowMalformed: true).trim();
        if (msg != discoveryProbeToken) return;
        final reply = jsonEncode({
          'app': 'ScaleS400F',
          'device_id': _deviceId ?? 'pc',
          'display_name': Platform.localHostname,
          'port': boundPort,
        });
        _udpSocket!.send(utf8.encode(reply), dg.address, dg.port);
      });
    } catch (e) {
      logger.warning(
        'Sync',
        'No se pudo iniciar UDP discovery ($discoveryUdpPort): $e',
      );
    }
  }

  Future<LanPairingPayload> buildPairingPayload({String? overrideHost}) async {
    final id = _deviceId ?? await credentialsStore.getOrCreateLocalDeviceId();
    final secret = await getOrCreateServerSecret();
    final ips = await detectLocalLanIps();
    final host = overrideHost ?? (ips.isNotEmpty ? ips.first : '127.0.0.1');
    return LanPairingPayload(
      peerDeviceId: id,
      displayName: Platform.localHostname,
      host: host,
      port: boundPort,
      secretKeyB64: secret,
    );
  }

  static Future<List<String>> detectLocalLanIps() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      final ips = <String>[];
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final ip = addr.address;
          if (!ip.startsWith('169.254.')) {
            ips.add(ip);
          }
        }
      }
      return ips;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      if (request.method == 'GET' && request.uri.path == '/health') {
        await _writeJson(request.response, HttpStatus.ok, {
          'ok': true,
          'app': 'ScaleS400F',
          'device_id': _deviceId ?? 'pc',
          'display_name': Platform.localHostname,
          'port': boundPort,
        });
        return;
      }

      if (request.method == 'POST' && request.uri.path == '/sync') {
        await _handleSyncPost(request);
        return;
      }

      await _writeJson(request.response, HttpStatus.notFound, {
        'error': 'not_found',
      });
    } catch (e) {
      logger.error('Sync', 'Error procesando petición LAN: $e');
      await _writeJson(request.response, HttpStatus.internalServerError, {
        'error': 'internal_error',
      });
    }
  }

  Future<String?> _readLimitedBody(HttpRequest request) async {
    if (request.contentLength > maxBodyBytes) {
      try {
        await request.drain<void>().timeout(const Duration(milliseconds: 200));
      } catch (_) {}
      return null;
    }
    final builder = BytesBuilder(copy: false);
    var total = 0;
    var exceeded = false;
    await for (final chunk in request) {
      total += chunk.length;
      if (total > maxBodyBytes) {
        exceeded = true;
        builder.clear();
        if (total > maxBodyBytes * 4) {
          break;
        }
        continue;
      }
      builder.add(chunk);
    }
    if (exceeded) return null;
    return utf8.decode(builder.takeBytes(), allowMalformed: false);
  }

  Future<void> _handleSyncPost(HttpRequest request) async {
    final secret = await getOrCreateServerSecret();
    String? bodyStr;
    try {
      bodyStr = await _readLimitedBody(request);
    } on FormatException {
      await _writeJson(request.response, HttpStatus.badRequest, {
        'error': 'invalid_utf8',
      });
      return;
    }
    if (bodyStr == null) {
      logger.warning(
        'Sync',
        'Rechazado POST /sync: payload supera límite ($maxBodyBytes bytes)',
      );
      request.response.persistentConnection = false;
      await _writeJson(request.response, HttpStatus.requestEntityTooLarge, {
        'error': 'payload_too_large',
      });
      return;
    }

    Map<String, dynamic> envelope;
    try {
      final decoded = jsonDecode(bodyStr);
      if (decoded is! Map<String, dynamic>) {
        await _writeJson(request.response, HttpStatus.badRequest, {
          'error': 'invalid_json',
        });
        return;
      }
      envelope = decoded;
    } catch (_) {
      await _writeJson(request.response, HttpStatus.badRequest, {
        'error': 'invalid_json',
      });
      return;
    }

    Map<String, dynamic> decrypted;
    try {
      decrypted = _crypto.decryptEnvelope(
        envelope: envelope,
        secretKeyB64: secret,
      );
    } on LanSyncCryptoException catch (e) {
      logger.warning('Sync', 'Rechazado POST /sync: ${e.message}');
      await _writeJson(
        request.response,
        e.isBadRequest ? HttpStatus.badRequest : HttpStatus.unauthorized,
        {'error': e.message},
      );
      return;
    }

    SyncBundle remoteBundle;
    try {
      remoteBundle = SyncBundle.fromJson(decrypted);
    } catch (_) {
      await _writeJson(request.response, HttpStatus.badRequest, {
        'error': 'invalid_sync_bundle',
      });
      return;
    }

    final syncResult = await repository.executeAtomicServerSync(
      remoteBundle: remoteBundle,
      mergeEngine: _mergeEngine,
      remoteIp: request.connectionInfo?.remoteAddress.address,
      serverPort: boundPort,
    );

    final responseBundle = SyncBundle(
      deviceId: _deviceId ?? 'pc',
      generatedAtUtc: syncResult.serverNowUtc,
      cursorSinceUtc: remoteBundle.cursorSinceUtc,
      serverCursorUtc: syncResult.serverCursorUtc,
      profiles: syncResult.responseProfiles,
      measurements: syncResult.responseMeasurements,
      bodyTapeMeasurements: syncResult.responseBodyTape,
    );

    final encryptedReply = _crypto.encryptEnvelope(
      deviceId: _deviceId ?? 'pc',
      secretKeyB64: secret,
      payloadJson: responseBundle.toJson(),
    );

    logger.info(
      'Sync',
      'POST /sync OK: recibidos=${remoteBundle.measurements.length}, '
          'fusionados=${syncResult.outcome.mergedCount}, devueltos=${syncResult.responseMeasurements.length}',
    );
    await _writeJson(request.response, HttpStatus.ok, encryptedReply);
  }

  Future<void> _writeJson(
    HttpResponse response,
    int statusCode,
    Map<String, dynamic> data,
  ) async {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(data));
    await response.close();
  }

  Future<void> stop() async {
    _udpSocket?.close();
    _udpSocket = null;
    await _httpServer?.close(force: true);
    _httpServer = null;
  }
}
