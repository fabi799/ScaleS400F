import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/security/scale_credentials.dart';
import '../../domain/ble_protocol/s400_constants.dart';
import '../shared/providers.dart';

/// Guía paso a paso de Onboarding BLE para la Xiaomi Scale S400.
class BleOnboardingScreen extends ConsumerStatefulWidget {
  const BleOnboardingScreen({super.key});

  @override
  ConsumerState<BleOnboardingScreen> createState() =>
      _BleOnboardingScreenState();
}

class _BleOnboardingScreenState extends ConsumerState<BleOnboardingScreen> {
  final _macCtrl = TextEditingController();
  final _bleKeyCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  BleCaptureMode _mode = BleCaptureMode.afterWeighIn;
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _macCtrl.dispose();
    _bleKeyCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  void _populate(ScaleCredentials creds) {
    if (_loaded) return;
    _loaded = true;
    _macCtrl.text = creds.mac;
    _bleKeyCtrl.text = creds.bleKey;
    _tokenCtrl.text = creds.loginToken;
    _mode = creds.captureMode;
  }

  Future<void> _save() async {
    final mac = _macCtrl.text.trim();
    final bleKey = _bleKeyCtrl.text.trim();
    final token = _tokenCtrl.text.trim();

    if (!isValidMac(mac)) {
      _showError('Dirección MAC inválida. Formato esperado: AA:BB:CC:DD:EE:FF');
      return;
    }
    if (bleKey.isNotEmpty && !isValidBleKey(bleKey)) {
      _showError('ble_key debe tener exactamente 32 caracteres hexadecimales.');
      return;
    }
    if (token.isNotEmpty && !isValidLoginToken(token)) {
      _showError(
        'login_token debe tener exactamente 24 caracteres hexadecimales.',
      );
      return;
    }

    final creds = ScaleCredentials(
      mac: normalizeMac(mac),
      bleKey: normalizeHex(bleKey),
      loginToken: normalizeHex(token),
      captureMode: _mode,
    );
    if (!creds.isReadyForSelectedMode) {
      _showError(
        'El modo ${_mode.title} requiere '
        '${_mode == BleCaptureMode.passiveOnly ? 'ble_key (32 hex)' : 'login_token (24 hex)'}.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(scaleCredentialsProvider.notifier).save(creds);
      ref
          .read(diagnosticLoggerProvider)
          .info(
            'BLE',
            'Credenciales S400 actualizadas para ${creds.mac} (${creds.captureMode.wire})',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Credenciales guardadas de forma segura (Keystore / Credential Manager).',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final credsAsync = ref.watch(scaleCredentialsProvider);
    final creds = credsAsync.value;
    if (creds != null) {
      _populate(creds);
    }
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding BLE · Xiaomi S400')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StepCard(
                  step: '1',
                  title: 'Exporta tu histórico de Xiaomi Smart Home primero',
                  body: 'Antes de desconectar la báscula de la app oficial, solicita tu exportación RGPD en account.xiaomi.com (Smart Home) para importarla después en Fase 3 sin perder años de datos.',
                ),
                const SizedBox(height: 12),
                _StepCard(
                  step: '2',
                  title: 'Extrae MAC, ble_key y login_token (una sola vez)',
                  body: 'Ejecuta Xiaomi-cloud-tokens-extractor (preferiblemente con login por QR) y anota los 3 valores de yunmai.scales.ms104: MAC (AA:BB:CC:DD:EE:FF), ble_key (32 hex) y login_token (24 hex).',
                ),
                const SizedBox(height: 12),
                _StepCard(
                  step: '3',
                  title: 'Elimina la S400 de Xiaomi Home SIN factory reset',
                  body: 'La S400 solo admite un cliente BLE autenticado a la vez. Borra el dispositivo desde Xiaomi Home sin resetear la báscula de fábrica (un reset rotaría el login_token).',
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paso 4 · Credenciales seguras y modo de captura',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _macCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Dirección MAC BLE',
                            hintText: 'AA:BB:CC:DD:EE:FF',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _tokenCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'login_token (24 hex · GATT Mi Home v2)',
                            hintText: '00112233445566778899aabb',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _bleKeyCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText:
                                'ble_key / bindkey (32 hex · Pasivo 0xFE95)',
                            hintText: '0123456789abcdef0123456789abcdef',
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Modo de captura BLE (Android)',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        RadioGroup<BleCaptureMode>(
                          groupValue: _mode,
                          onChanged: (v) {
                            if (v != null) setState(() => _mode = v);
                          },
                          child: Column(
                            children: [
                              for (final m in BleCaptureMode.values)
                                RadioListTile<BleCaptureMode>(
                                  contentPadding: EdgeInsets.zero,
                                  value: m,
                                  title: Text(m.title),
                                  subtitle: Text(m.description),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: const Icon(Icons.lock_outline),
                              label: Text(
                                _saving
                                    ? 'Guardando...'
                                    : 'Guardar en almacenamiento seguro',
                              ),
                            ),
                            const SizedBox(width: 12),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () async {
                                      await ref
                                          .read(
                                            scaleCredentialsProvider.notifier,
                                          )
                                          .clear();
                                      _macCtrl.clear();
                                      _bleKeyCtrl.clear();
                                      _tokenCtrl.clear();
                                    },
                              child: const Text('Limpiar'),
                            ),
                          ],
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

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.body,
  });

  final String step;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              child: Text(
                step,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.78,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
