import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/ble_protocol/measurement_deduplicator.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/scale_transport.dart';
import '../../platform/ble_android/android_ble_s400_transport.dart';
import '../onboarding_ble/ble_onboarding_screen.dart';
import '../shared/providers.dart';

/// Modo Pesaje Rápido (Android BLE real y Simulador multiplataforma).
///
/// Números gigantes tabulares legibles de pie, estado de máquina BLE en vivo,
/// háptico suave al estabilizar, etiquetado en 1 toque y lectura Backfill S400.
class QuickWeighInScreen extends ConsumerStatefulWidget {
  const QuickWeighInScreen({
    super.key,
    required this.profile,
    this.referenceWeightKg,
  });

  final UserProfile profile;
  final double? referenceWeightKg;

  @override
  ConsumerState<QuickWeighInScreen> createState() => _QuickWeighInScreenState();
}

class _QuickWeighInScreenState extends ConsumerState<QuickWeighInScreen> {
  StreamSubscription<ScaleLiveReading>? _readingSub;
  StreamSubscription<ScaleConnectionState>? _stateSub;

  ScaleLiveReading? _reading;
  ScaleConnectionState _connState = ScaleConnectionState.idle;
  String _selectedTag = 'Ayunas';
  String? _error;
  bool _saving = false;
  bool _backfilling = false;
  bool _hapticPlayed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startCapture());
  }

  @override
  void dispose() {
    _readingSub?.cancel();
    _stateSub?.cancel();
    ref.read(scaleTransportProvider).stop();
    super.dispose();
  }

  void _startCapture() {
    final transport = ref.read(scaleTransportProvider);
    _readingSub?.cancel();
    _stateSub?.cancel();

    setState(() {
      _error = null;
      _reading = null;
      _hapticPlayed = false;
    });

    _stateSub = transport.connectionState.listen((st) {
      if (!mounted) return;
      setState(() => _connState = st);
    });

    _readingSub = transport
        .startLiveWeighIn(
          profile: widget.profile,
          referenceWeightKg: widget.referenceWeightKg,
        )
        .listen(
          (r) {
            if (!mounted) return;
            if (r.isStable && !_hapticPlayed) {
              _hapticPlayed = true;
              HapticFeedback.mediumImpact();
            }
            setState(() => _reading = r);
          },
          onError: (Object err) {
            if (!mounted) return;
            setState(() => _error = err.toString());
          },
        );
  }

  Future<void> _saveCurrentReading() async {
    final r = _reading;
    if (r == null || !r.isStable || _saving) return;
    setState(() => _saving = true);
    try {
      final transport = ref.read(scaleTransportProvider);
      final m = await transport.finalizeWeighIn(
        profile: widget.profile,
        finalWeightKg: r.weightKg,
        tags: [_selectedTag],
      );
      final action = await ref
          .read(measurementRepositoryProvider)
          .upsertWithDeduplication(m);
      // Outbox + escritura asíncrona en Android Health Connect si está activo
      if (action != DedupAction.skipDuplicate &&
          ref.read(healthAutoSyncEnabledProvider)) {
        final repo = ref.read(measurementRepositoryProvider);
        final outboxId = await repo.enqueueOutbox(
          target: 'health_connect',
          entityType: 'measurement',
          entityUuid: m.uuid,
        );
        unawaited(() async {
          final ok = await ref
              .read(externalHealthGatewayProvider)
              .writeMeasurement(m);
          if (ok) {
            await repo.markOutboxDone(outboxId);
          } else {
            await repo.markOutboxFailed(
              outboxId,
              'Escritura pendiente en Health Connect',
            );
          }
        }());
      }
      if (!mounted) return;
      final msg = switch (action) {
        DedupAction.insertNew =>
          'Pesaje guardado (${m.weightKg.toStringAsFixed(1)} kg)',
        DedupAction.upgradeExisting =>
          'Pesaje actualizado con evaluación más completa',
        DedupAction.skipDuplicate =>
          'Medición duplicada omitida automáticamente',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runManualBackfill() async {
    final transport = ref.read(scaleTransportProvider);
    if (transport is! AndroidBleS400Transport || _backfilling) return;
    setState(() {
      _backfilling = true;
      _error = null;
    });
    try {
      await transport.stop();
      final list = await transport.syncOfflineBackfill(widget.profile);
      final repo = ref.read(measurementRepositoryProvider);
      var imported = 0;
      for (final m in list) {
        final action = await repo.upsertWithDeduplication(m);
        if (action != DedupAction.skipDuplicate) imported++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Memoria S400 leída: $imported nuevos/actualizados de ${list.length} registros.',
          ),
        ),
      );
      if (imported > 0) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _backfilling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transport = ref.watch(scaleTransportProvider);
    final theme = Theme.of(context);
    final r = _reading;
    final stable = r?.isStable ?? false;
    final isRealAndroidBle = transport is AndroidBleS400Transport;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modo Pesaje Rápido'),
        actions: [
          IconButton(
            tooltip: 'Configurar BLE S400',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BleOnboardingScreen(),
                ),
              );
            },
            icon: const Icon(Icons.bluetooth_searching),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Chip(
                      avatar: Icon(
                        isRealAndroidBle
                            ? Icons.bluetooth_connected
                            : Icons.science_outlined,
                        size: 16,
                      ),
                      label: Text(
                        '${transport.transportName} · ${_connState.label}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      r == null || r.weightKg <= 0
                          ? '--.-'
                          : r.weightKg.toStringAsFixed(1),
                      style: AppTextStyles.numeric(
                        theme.textTheme.displayLarge,
                        fontSize: 78,
                        fontWeight: FontWeight.w800,
                        color: stable
                            ? AppColors.optimal
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'kg',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _backfilling ? null : (r?.progress ?? 0.08),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _error ?? r?.statusMessage ?? 'Preparando báscula S400...',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _error != null
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _startCapture,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const BleOnboardingScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.tune),
                          label: const Text('Onboarding BLE'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Center(
                    child: Wrap(
                      spacing: 8,
                      children: ['Ayunas', 'Normal', 'Post-entreno']
                          .map(
                            (tag) => ChoiceChip(
                              label: Text(tag),
                              selected: _selectedTag == tag,
                              onSelected: (_) =>
                                  setState(() => _selectedTag = tag),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: stable && !_saving ? _saveCurrentReading : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      _saving ? 'Guardando...' : 'Confirmar y guardar pesaje',
                    ),
                  ),
                  if (isRealAndroidBle) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _backfilling ? null : _runManualBackfill,
                      icon: const Icon(Icons.download_for_offline_outlined),
                      label: Text(
                        _backfilling
                            ? 'Leyendo memoria interna...'
                            : 'Leer memoria S400 ahora (Backfill)',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
