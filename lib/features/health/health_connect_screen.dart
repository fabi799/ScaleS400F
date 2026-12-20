import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../platform/platform_registry.dart';
import '../shared/providers.dart';

/// Configuración de Android Health Connect y guía del puente a Huawei Health.
class HealthConnectScreen extends ConsumerStatefulWidget {
  const HealthConnectScreen({super.key});

  @override
  ConsumerState<HealthConnectScreen> createState() =>
      _HealthConnectScreenState();
}

class _HealthConnectScreenState extends ConsumerState<HealthConnectScreen> {
  bool? _hasPerms;
  bool _busy = false;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPermissions());
  }

  Future<void> _checkPermissions() async {
    final gw = ref.read(externalHealthGatewayProvider);
    final ok = await gw.hasPermissions();
    if (mounted) setState(() => _hasPerms = ok);
  }

  Future<void> _requestPermissions() async {
    setState(() => _busy = true);
    try {
      final ok = await ref
          .read(externalHealthGatewayProvider)
          .requestPermissions();
      if (!mounted) return;
      setState(() {
        _hasPerms = ok;
        _statusMsg = ok
            ? 'Permisos de Health Connect concedidos.'
            : 'Permisos no concedidos o Health Connect no instalado.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testWriteLatest() async {
    final latest = ref.read(overviewSummaryProvider).latest;
    if (latest == null) {
      setState(() => _statusMsg = 'No hay ninguna medición local para probar.');
      return;
    }
    setState(() => _busy = true);
    try {
      final ok = await ref
          .read(externalHealthGatewayProvider)
          .writeMeasurement(latest);
      if (!mounted) return;
      setState(
        () => _statusMsg = ok
            ? 'Escritura de prueba completada (${latest.weightKg.toStringAsFixed(1)} kg).'
            : 'No se pudo escribir en Health Connect. Comprueba los permisos.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final autoWrite = ref.watch(healthAutoSyncEnabledProvider);
    final gw = ref.watch(externalHealthGatewayProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Health Connect · Huawei Health')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          gw.gatewayName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!PlatformRegistry.isAndroid)
                          const Text(
                            'Health Connect está disponible únicamente en Android. '
                            'En Windows PC los datos se reciben desde Android vía LAN Sync.',
                          )
                        else ...[
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Escribir cada nuevo pesaje en Health Connect',
                            ),
                            subtitle: const Text(
                              'Envía peso, % grasa, masa magra, hueso, agua y FC vía cola Outbox sin bloquear el guardado local.',
                            ),
                            value: autoWrite,
                            onChanged: (v) => ref
                                .read(healthAutoSyncEnabledProvider.notifier)
                                .setEnabled(v),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Estado de permisos: ${_hasPerms == true ? 'Concedidos' : 'Pendientes'}',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: _busy ? null : _requestPermissions,
                                icon: const Icon(Icons.verified_user_outlined),
                                label: const Text(
                                  'Solicitar / Verificar permisos',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _testWriteLatest,
                                icon: const Icon(Icons.send_outlined),
                                label: const Text(
                                  'Probar escritura último pesaje',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Puente hacia Huawei Health (vía Health Sync)',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '1. Activa la escritura automática en Android Health Connect arriba.\n'
                          '2. Instala Health Sync en tu Android y selecciona origen: Health Connect -> destino: Huawei Health.\n'
                          '3. Marca Peso y Composición Corporal en Health Sync.\n'
                          '4. Cada pesaje capturado en ScaleS400F pasará automáticamente a Huawei Health en segundos.',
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
