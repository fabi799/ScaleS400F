import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:multicast_dns/multicast_dns.dart';

import '../../core/logging/diagnostic_logger.dart';
import '../../core/security/secure_credentials_store.dart';
import '../../data/repositories/measurement_repository.dart';
import '../../domain/sync/deterministic_merge_engine.dart';
import '../../domain/sync/lan_sync_crypto.dart';
import '../../domain/sync/sync_models.dart';
import '../../domain/sync/sync_provider.dart';
import 'lan_sync_server.dart';

/// Cliente **LAN Sync Wi-Fi "Plus"** (Android → Windows PC, ADR-005).
///
/// Implementa triple descubrimiento (IP cacheada → UDP Broadcast 41400 →
/// mDNS `_scales400._tcp`), cifrado AEAD `AES-256-GCM` y merge determinista
/// atómico en una sola petición `POST /sync`.
class LanSyncClient implements SyncProvider {
  LanSyncClient({
    required this.repository,
    required this.credentialsStore,
    required this.logger,
    this.discoveryUdpPort = 41400,
    LanSyncCrypto? crypto,
    DeterministicMergeEngine? mergeEngine,
  }) : _crypto = crypto ?? LanSyncCrypto(),
       _mergeEngine = mergeEngine ?? const DeterministicMergeEngine();

  final MeasurementRepository repository;
  final SecureCredentialsStore credentialsStore;
  final DiagnosticLogger logger;
  final int discoveryUdpPort;
  final LanSyncCrypto _crypto;
  final DeterministicMergeEngine _mergeEngine;

  @override
  String get providerName => 'LAN Sync Wi-Fi "Plus"';

  /// Empareja un PC desde el URI del código QR (o código pegado manualmente).
  Future<SyncPeerRecord> pairFromPayload(LanPairingPayload payload) async {
    await credentialsStore.saveLanPeerSecret(
      payload.peerDeviceId,
      payload.secretKeyB64,
    );
    final peer = SyncPeerRecord(
      peerDeviceId: payload.peerDeviceId,
      displayName: payload.displayName,
      lastKnownIp: payload.host,
      port: payload.port,
      pairedAtUtc: DateTime.now().toUtc(),
    );
    await repository.upsertSyncPeer(peer);
    logger.info(
      'Sync',
      'PC emparejado por QR: ${payload.displayName} (${payload.host}:${payload.port})',
    );
    return peer;
  }

  /// Triple descubrimiento: IP cacheada -> UDP Broadcast 41400 -> mDNS.
  @override
  Future<List<LanPeerInfo>> discoverPeers() async {
    final found = <String, LanPeerInfo>{};

    // 1. Probar peers conocidos por última IP cacheada (ultra-rápido)
    final savedPeers = await repository.watchSyncPeers().first;
    for (final p in savedPeers) {
      if (p.lastKnownIp == null || p.lastKnownIp!.isEmpty) continue;
      final probed = await probeHealth(p.lastKnownIp!, p.port);
      if (probed != null) {
        found[probed.peerDeviceId] = probed;
      }
    }

    // 2. Sonda UDP Broadcast en puerto 41400
    final udpFound = await _discoverViaUdpBroadcast();
    for (final info in udpFound) {
      found.putIfAbsent(info.peerDeviceId, () => info);
    }

    // 3. Consulta mDNS `_scales400._tcp.local` (Dart puro)
    final mdnsFound = await _discoverViaMdns();
    for (final info in mdnsFound) {
      found.putIfAbsent(info.peerDeviceId, () => info);
    }

    return found.values.toList();
  }

  Future<LanPeerInfo?> probeHealth(
    String host,
    int port, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client
          .getUrl(Uri.parse('http://$host:$port/health'))
          .timeout(timeout);
      final resp = await req.close().timeout(timeout);
      if (resp.statusCode != HttpStatus.ok) return null;
      final body = await utf8.decoder.bind(resp).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['ok'] != true) return null;
      return LanPeerInfo(
        peerDeviceId: json['device_id']?.toString() ?? host,
        displayName: json['display_name']?.toString() ?? 'Windows PC',
        host: host,
        port: (json['port'] as num?)?.toInt() ?? port,
        discoveredVia: 'IP cacheada',
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<List<LanPeerInfo>> _discoverViaUdpBroadcast() async {
    final results = <LanPeerInfo>[];
    RawDatagramSocket? socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;
      final sub = socket.listen((event) {
        if (event != RawSocketEvent.read) return;
        final dg = socket!.receive();
        if (dg == null) return;
        try {
          final map = jsonDecode(utf8.decode(dg.data)) as Map<String, dynamic>;
          if (map['app'] != 'ScaleS400F') return;
          results.add(
            LanPeerInfo(
              peerDeviceId: map['device_id']?.toString() ?? dg.address.address,
              displayName: map['display_name']?.toString() ?? 'Windows PC',
              host: dg.address.address,
              port: (map['port'] as num?)?.toInt() ?? 41401,
              discoveredVia: 'UDP Broadcast',
            ),
          );
        } catch (_) {}
      });

      final payload = utf8.encode(LanSyncServer.discoveryProbeToken);
      socket.send(
        payload,
        InternetAddress('255.255.255.255'),
        discoveryUdpPort,
      );
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      await sub.cancel();
    } catch (_) {
      // Ignorar si la red bloquea broadcast; mDNS / IP manual siguen activos
    } finally {
      socket?.close();
    }
    return results;
  }

  Future<List<LanPeerInfo>> _discoverViaMdns() async {
    final results = <LanPeerInfo>[];
    final mdns = MDnsClient();
    try {
      await mdns.start();
      await for (final ptr
          in mdns
              .lookup<PtrResourceRecord>(
                ResourceRecordQuery.serverPointer('_scales400._tcp.local'),
              )
              .timeout(const Duration(milliseconds: 1200))) {
        await for (final srv
            in mdns
                .lookup<SrvResourceRecord>(
                  ResourceRecordQuery.service(ptr.domainName),
                )
                .timeout(const Duration(milliseconds: 800))) {
          await for (final ip
              in mdns
                  .lookup<IPAddressResourceRecord>(
                    ResourceRecordQuery.addressIPv4(srv.target),
                  )
                  .timeout(const Duration(milliseconds: 800))) {
            final probed = await probeHealth(ip.address.address, srv.port);
            if (probed != null) {
              results.add(
                LanPeerInfo(
                  peerDeviceId: probed.peerDeviceId,
                  displayName: probed.displayName,
                  host: ip.address.address,
                  port: srv.port,
                  discoveredVia: 'mDNS',
                ),
              );
            }
          }
        }
      }
    } catch (_) {
      // Timeout normal si no hay anunciador mDNS en la LAN
    } finally {
      mdns.stop();
    }
    return results;
  }

  @override
  Future<SyncResult> syncWithPeer(
    SyncPeerRecord peer, {
    bool fullResync = false,
  }) async {
    final secret = await credentialsStore.loadLanPeerSecret(peer.peerDeviceId);
    if (secret == null || secret.isEmpty) {
      throw StateError(
        'Falta la clave secreta para ${peer.displayName}. Vuelve a escanear el QR.',
      );
    }

    var host = peer.lastKnownIp;
    var port = peer.port;

    // Si la IP cacheada no responde, intentar redescubrimiento automático
    if (host == null || (await probeHealth(host, port)) == null) {
      final discovered = await discoverPeers();
      final match = discovered.where(
        (d) => d.peerDeviceId == peer.peerDeviceId,
      );
      if (match.isNotEmpty) {
        host = match.first.host;
        port = match.first.port;
      }
    }

    if (host == null || host.isEmpty) {
      throw StateError(
        'No se encontró el PC ${peer.displayName} en la red local. '
        'Abre ScaleS400F en Windows y activa el servidor LAN Sync.',
      );
    }

    final localDeviceId = await credentialsStore.getOrCreateLocalDeviceId();
    final sinceUtc = fullResync ? null : peer.lastSyncCursorUtc;

    final outgoingProfiles = await repository.getAllProfilesForSync();
    final outgoingMeasurements = await repository.getAllMeasurementsForSync(
      sinceUtc: sinceUtc,
    );
    final outgoingBodyTape = await repository.getAllBodyTapeForSync(
      sinceUtc: sinceUtc,
    );

    final now = DateTime.now().toUtc();
    final bundle = SyncBundle(
      deviceId: localDeviceId,
      generatedAtUtc: now,
      cursorSinceUtc: sinceUtc,
      profiles: outgoingProfiles,
      measurements: outgoingMeasurements,
      bodyTapeMeasurements: outgoingBodyTape,
    );

    final envelope = _crypto.encryptEnvelope(
      deviceId: localDeviceId,
      secretKeyB64: secret,
      payloadJson: bundle.toJson(),
    );

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    Map<String, dynamic> responseEnvelope;
    try {
      final req = await client
          .postUrl(Uri.parse('http://$host:$port/sync'))
          .timeout(const Duration(seconds: 15));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(envelope));
      final resp = await req.close().timeout(const Duration(seconds: 20));
      final body = await utf8.decoder.bind(resp).join();
      if (resp.statusCode != HttpStatus.ok) {
        throw StateError(
          'El servidor rechazó la sincronización (HTTP ${resp.statusCode}): $body',
        );
      }
      responseEnvelope = jsonDecode(body) as Map<String, dynamic>;
    } finally {
      client.close(force: true);
    }

    final decryptedResp = _crypto.decryptEnvelope(
      envelope: responseEnvelope,
      secretKeyB64: secret,
    );
    final remoteBundle = SyncBundle.fromJson(decryptedResp);

    final outcome = await repository.executeAtomicClientSync(
      remoteBundle: remoteBundle,
      mergeEngine: _mergeEngine,
    );

    // Usar el cursor devuelto por el servidor (con margen -5 min) en vez del
    // reloj local del cliente para tolerar desfases horarios sin perder cambios.
    final serverCursor =
        remoteBundle.serverCursorUtc ??
        remoteBundle.generatedAtUtc.toUtc().subtract(
          const Duration(minutes: 5),
        );
    final completedAt = remoteBundle.generatedAtUtc.toUtc();
    await repository.updatePeerCursor(
      peer.peerDeviceId,
      serverCursor,
      lastKnownIp: host,
      port: port,
    );

    // Drenar cola outbox de lan_sync
    final pendingOutbox = await repository.getPendingOutbox('lan_sync');
    for (final item in pendingOutbox) {
      await repository.markOutboxDone(item.id);
    }

    logger.info(
      'Sync',
      'LAN Sync completado con ${peer.displayName}: enviados=${outgoingMeasurements.length}, '
          'recibidos=${remoteBundle.measurements.length}, fusionados=${outcome.mergedCount}',
    );

    return SyncResult(
      peerName: peer.displayName,
      pushedMeasurements: outgoingMeasurements.length,
      pulledMeasurements: remoteBundle.measurements.length,
      mergedMeasurements: outcome.mergedCount,
      completedAtUtc: completedAt,
    );
  }
}
