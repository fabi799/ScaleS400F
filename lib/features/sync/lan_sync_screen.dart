import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/sync/sync_models.dart';
import '../../platform/platform_registry.dart';
import '../shared/providers.dart';
import 'qr_pairing_scanner_screen.dart';

/// Pantalla unificada de **LAN Sync Wi-Fi "Plus"** (ADR-005):
/// - Windows PC: Servidor HTTP (puerto fijo 41401) + QR de emparejamiento + aviso Firewall.
/// - Android: Cliente con botón "Sincronizar con PC", escáner QR, triple descubrimiento y respaldo manual.
class LanSyncScreen extends ConsumerStatefulWidget {
  const LanSyncScreen({super.key});

  @override
  ConsumerState<LanSyncScreen> createState() => _LanSyncScreenState();
}

class _LanSyncScreenState extends ConsumerState<LanSyncScreen> {
  LanPairingPayload? _pairingPayload;
  List<LanPeerInfo> _discovered = const [];
  final _manualCodeCtrl = TextEditingController();
  bool _busy = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshServerInfo());
  }

  @override
  void dispose() {
    _manualCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshServerInfo() async {
    final server = ref.read(lanSyncServerProvider);
    if (server.isRunning) {
      final payload = await server.buildPairingPayload();
      if (mounted) setState(() => _pairingPayload = payload);
    }
  }

  Future<void> _toggleServer(bool enable) async {
    setState(() {
      _busy = true;
      _statusMsg = null;
    });
    try {
      final server = ref.read(lanSyncServerProvider);
      if (enable) {
        await server.start();
        final payload = await server.buildPairingPayload();
        setState(() {
          _pairingPayload = payload;
          _statusMsg =
              'Servidor LAN escuchando en ${payload.host}:${payload.port} (AEAD AES-256-GCM activo).';
        });
      } else {
        await server.stop();
        setState(() {
          _pairingPayload = null;
          _statusMsg = 'Servidor LAN detenido.';
        });
      }
    } catch (e) {
      setState(() => _statusMsg = 'Error servidor LAN: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rotateSecret() async {
    final server = ref.read(lanSyncServerProvider);
    await server.rotateServerSecret();
    final payload = await server.buildPairingPayload();
    if (!mounted) return;
    setState(() {
      _pairingPayload = payload;
      _statusMsg =
          'Clave secreta rotada. Vuelve a escanear el QR desde Android.';
    });
  }

  Future<void> _scanQrAndPair() async {
    final payload = await Navigator.of(context).push<LanPairingPayload>(
      MaterialPageRoute<LanPairingPayload>(
        builder: (_) => const QrPairingScannerScreen(),
      ),
    );
    if (payload == null) return;
    await _pairWithPayload(payload);
  }

  Future<void> _pairFromManualCode() async {
    final payload = LanPairingPayload.tryParseUri(_manualCodeCtrl.text);
    if (payload == null) {
      setState(() => _statusMsg = 'Código de emparejamiento inválido.');
      return;
    }
    await _pairWithPayload(payload);
    _manualCodeCtrl.clear();
  }

  Future<void> _pairWithPayload(LanPairingPayload payload) async {
    setState(() => _busy = true);
    try {
      final peer = await ref
          .read(lanSyncClientProvider)
          .pairFromPayload(payload);
      if (!mounted) return;
      setState(
        () => _statusMsg =
            'Emparejado con ${peer.displayName} (${peer.lastKnownIp}:${peer.port}).',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discoverOnLan() async {
    setState(() {
      _busy = true;
      _statusMsg = 'Buscando PC en Wi-Fi (IP cacheada + UDP 41400 + mDNS)...';
    });
    try {
      final list = await ref.read(lanSyncClientProvider).discoverPeers();
      if (!mounted) return;
      setState(() {
        _discovered = list;
        _statusMsg = list.isEmpty
            ? 'No se detectó ningún PC activo. Abre ScaleS400F en Windows y activa el servidor.'
            : '${list.length} equipo(s) detectado(s) en la red local.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editPeerEndpoint(SyncPeerRecord peer) async {
    final hostCtrl = TextEditingController(text: peer.lastKnownIp ?? '');
    final portCtrl = TextEditingController(text: '${peer.port}');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar IP/Puerto · ${peer.displayName}'),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: hostCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dirección IP o host LAN',
                  hintText: '192.168.1.42',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: portCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Puerto TCP',
                  hintText: '41401',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    final newHost = hostCtrl.text.trim();
    final newPort = int.tryParse(portCtrl.text.trim());
    hostCtrl.dispose();
    portCtrl.dispose();

    if (confirmed != true) return;
    if (newHost.isEmpty || newPort == null || newPort < 1 || newPort > 65535) {
      if (!mounted) return;
      setState(
        () => _statusMsg = 'IP o puerto inválido. Introduce una IP LAN válida y puerto 1–65535.',
      );
      return;
    }

    await ref
        .read(measurementRepositoryProvider)
        .updatePeerEndpoint(peer.peerDeviceId, host: newHost, port: newPort);
    if (!mounted) return;
    setState(
      () => _statusMsg =
          'Dirección actualizada para ${peer.displayName}: $newHost:$newPort.',
    );
  }

  Future<void> _syncNow(SyncPeerRecord peer, {bool fullResync = false}) async {
    setState(() {
      _busy = true;
      _statusMsg = 'Sincronizando con ${peer.displayName}...';
    });
    try {
      final res = await ref
          .read(lanSyncClientProvider)
          .syncWithPeer(peer, fullResync: fullResync);
      if (!mounted) return;
      setState(
        () => _statusMsg =
            'Sync OK con ${res.peerName}: enviados ${res.pushedMeasurements}, '
            'recibidos ${res.pulledMeasurements}, fusionados ${res.mergedMeasurements}.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _statusMsg = 'Error de sincronización: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final server = ref.watch(lanSyncServerProvider);
    final peersAsync = ref.watch(syncPeersStreamProvider);
    final theme = Theme.of(context);
    final isWindows = PlatformRegistry.isWindowsDesktop;

    return Scaffold(
      appBar: AppBar(title: const Text('LAN Sync Wi-Fi "Plus"')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_statusMsg != null) ...[
                  Card(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(_statusMsg!),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // Panel Servidor (Windows PC)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.computer_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isWindows
                                    ? 'Servidor Local Windows (puerto 41401)'
                                    : 'Modo Servidor Local (uso principal en Windows PC)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Switch(
                              value: server.isRunning,
                              onChanged: _busy ? null : _toggleServer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aviso Firewall de Windows: cuando aparezca el diálogo la primera vez, '
                          'permite el acceso únicamente en Redes Privadas.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.72,
                            ),
                          ),
                        ),
                        if (server.isRunning && _pairingPayload != null) ...[
                          const SizedBox(height: 18),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: QrImageView(
                                data: _pairingPayload!.toPairingUri(),
                                size: 210,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              '${_pairingPayload!.host}:${_pairingPayload!.port} · AES-256-GCM',
                              style: AppTextStyles.numeric(
                                theme.textTheme.labelLarge,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: _pairingPayload!.toPairingUri(),
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Código de emparejamiento copiado.',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy),
                                label: const Text('Copiar código'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _rotateSecret,
                                icon: const Icon(Icons.key_outlined),
                                label: const Text('Rotar clave secreta'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Panel Cliente (Android -> PC)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.sync_rounded,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Sincronizar con PC (Cliente LAN)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (PlatformRegistry.isAndroid)
                              FilledButton.icon(
                                onPressed: _busy ? null : _scanQrAndPair,
                                icon: const Icon(Icons.qr_code_scanner),
                                label: const Text('Escanear QR del PC'),
                              ),
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _discoverOnLan,
                              icon: const Icon(Icons.radar),
                              label: const Text('Descubrir en Wi-Fi'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _manualCodeCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Pegar código scales400sync://pair (respaldo manual / Tailscale)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton.tonal(
                              onPressed: _busy ? null : _pairFromManualCode,
                              child: const Text('Emparejar'),
                            ),
                          ],
                        ),
                        if (_discovered.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            'Equipos detectados en red local:',
                            style: theme.textTheme.labelLarge,
                          ),
                          for (final d in _discovered)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.wifi),
                              title: Text(d.displayName),
                              subtitle: Text(
                                '${d.host}:${d.port} · vía ${d.discoveredVia}',
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 10),
                        Text(
                          'Dispositivos emparejados',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        peersAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (e, _) => Text('Error: $e'),
                          data: (peers) {
                            if (peers.isEmpty) {
                              return const Text(
                                'Aún no hay PC emparejado. Escanea el QR mostrado en Windows.',
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final p in peers)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color:
                                              theme.colorScheme.outlineVariant,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.devices,
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      p.displayName,
                                                      style: theme
                                                          .textTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${p.lastKnownIp ?? 'IP pendiente'}:${p.port}'
                                                      '${p.lastSyncCursorUtc != null ? ' · Últ. sync: ${DateFormat('dd/MM HH:mm').format(p.lastSyncCursorUtc!.toLocal())}' : ''}',
                                                      style: theme
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: theme
                                                                .colorScheme
                                                                .onSurface
                                                                .withValues(
                                                                  alpha: 0.72,
                                                                ),
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              FilledButton.tonalIcon(
                                                onPressed: _busy
                                                    ? null
                                                    : () => _syncNow(p),
                                                icon: const Icon(
                                                  Icons.sync,
                                                  size: 18,
                                                ),
                                                label: const Text(
                                                  'Sincronizar',
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Editar IP/Puerto',
                                                onPressed: _busy
                                                    ? null
                                                    : () =>
                                                          _editPeerEndpoint(p),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Resync completo',
                                                onPressed: _busy
                                                    ? null
                                                    : () => _syncNow(
                                                        p,
                                                        fullResync: true,
                                                      ),
                                                icon: const Icon(
                                                  Icons.sync_problem,
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Desvincular',
                                                onPressed: _busy
                                                    ? null
                                                    : () async {
                                                        await ref
                                                            .read(
                                                              credentialsStoreProvider,
                                                            )
                                                            .deleteLanPeerSecret(
                                                              p.peerDeviceId,
                                                            );
                                                        await ref
                                                            .read(
                                                              measurementRepositoryProvider,
                                                            )
                                                            .deleteSyncPeer(
                                                              p.peerDeviceId,
                                                            );
                                                      },
                                                icon: const Icon(
                                                  Icons.link_off_outlined,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
