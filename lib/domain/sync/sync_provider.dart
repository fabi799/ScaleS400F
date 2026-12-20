import 'sync_models.dart';

/// Interfaz desacoplada de sincronización (ADR-002 / ADR-005).
abstract class SyncProvider {
  String get providerName;

  Future<List<LanPeerInfo>> discoverPeers();

  Future<SyncResult> syncWithPeer(
    SyncPeerRecord peer, {
    bool fullResync = false,
  });
}
