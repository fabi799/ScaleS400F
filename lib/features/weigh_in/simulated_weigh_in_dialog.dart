import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/transport/mock_scale_transport.dart';
import '../../domain/transport/scale_transport.dart';
import '../shared/providers.dart';

class SimulatedWeighInDialog extends ConsumerStatefulWidget {
  const SimulatedWeighInDialog({
    super.key,
    required this.profile,
    this.referenceWeightKg,
  });

  final UserProfile profile;
  final double? referenceWeightKg;

  @override
  ConsumerState<SimulatedWeighInDialog> createState() =>
      _SimulatedWeighInDialogState();
}

class _SimulatedWeighInDialogState
    extends ConsumerState<SimulatedWeighInDialog> {
  late final MockScaleTransport _mock;
  StreamSubscription<ScaleLiveReading>? _sub;
  ScaleLiveReading? _reading;
  String _selectedTag = 'Ayunas';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _mock = MockScaleTransport(
      calculator: ref.read(bodyCompositionCalculatorProvider),
    );
    _sub = _mock
        .startLiveWeighIn(
          profile: widget.profile,
          referenceWeightKg: widget.referenceWeightKg,
        )
        .listen((reading) {
          if (!mounted) return;
          setState(() => _reading = reading);
        });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _mock.stop();
    _mock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final reading = _reading;
    if (reading == null || !reading.isStable || _saving) return;
    setState(() => _saving = true);
    final measurement = await _mock.finalizeWeighIn(
      profile: widget.profile,
      finalWeightKg: reading.weightKg,
      tags: [_selectedTag],
    );
    await ref
        .read(measurementRepositoryProvider)
        .upsertMeasurement(measurement);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = _reading;
    final stable = r?.isStable ?? false;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.monitor_weight_outlined),
          SizedBox(width: 10),
          Text('Pesaje simulado S400'),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(
              r == null || r.weightKg <= 0
                  ? '--.-'
                  : r.weightKg.toStringAsFixed(1),
              style: AppTextStyles.numeric(
                theme.textTheme.displayLarge,
                fontWeight: FontWeight.w800,
                color: stable ? AppColors.optimal : theme.colorScheme.primary,
              ),
            ),
            Text('kg', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: r?.progress ?? 0.05,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 10),
            Text(
              r?.statusMessage ?? 'Iniciando simulador...',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (stable) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                children: ['Ayunas', 'Normal', 'Post-entreno']
                    .map(
                      (tag) => ChoiceChip(
                        label: Text(tag),
                        selected: _selectedTag == tag,
                        onSelected: (_) => setState(() => _selectedTag = tag),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: stable && !_saving ? _save : null,
          child: Text(_saving ? 'Guardando...' : 'Guardar pesaje'),
        ),
      ],
    );
  }
}
