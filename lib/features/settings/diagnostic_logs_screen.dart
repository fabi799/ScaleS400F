import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../shared/providers.dart';

/// Visor de logs de diagnóstico sanitizados (ADR-008).
class DiagnosticLogsScreen extends ConsumerStatefulWidget {
  const DiagnosticLogsScreen({super.key});

  @override
  ConsumerState<DiagnosticLogsScreen> createState() =>
      _DiagnosticLogsScreenState();
}

class _DiagnosticLogsScreenState extends ConsumerState<DiagnosticLogsScreen> {
  String? _category;

  static const _categories = [
    null,
    'BLE',
    'Sync',
    'Import',
    'HealthConnect',
    'DB',
  ];

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(diagnosticLogsStreamProvider(_category));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs sanitizados'),
        actions: [
          IconButton(
            tooltip: 'Copiar logs',
            onPressed: () {
              final logs = logsAsync.value ?? const [];
              final text = logs
                  .map(
                    (l) =>
                        '[${l.timestampUtc.toIso8601String()}][${l.category}][${l.level}] ${l.messageSanitized}',
                  )
                  .join('\n');
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logs sanitizados copiados al portapapeles.'),
                ),
              );
            },
            icon: const Icon(Icons.copy_all_outlined),
          ),
          IconButton(
            tooltip: 'Limpiar logs',
            onPressed: () async {
              await ref
                  .read(measurementRepositoryProvider)
                  .clearDiagnosticLogs();
            },
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories
                  .map(
                    (cat) => FilterChip(
                      label: Text(cat ?? 'Todos'),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: logsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (logs) {
                if (logs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay eventos registrados en esta categoría.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final log = logs[idx];
                    final ts = DateFormat('dd/MM HH:mm:ss')
                        .format(log.timestampUtc.toLocal());
                    final levelColor = switch (log.level) {
                      'ERROR' => AppColors.alert,
                      'WARN' => AppColors.warning,
                      _ => AppColors.primary,
                    };
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: levelColor.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${log.category} · ${log.level}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: levelColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  ts,
                                  style: AppTextStyles.numeric(
                                    theme.textTheme.labelSmall,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              log.messageSanitized,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
