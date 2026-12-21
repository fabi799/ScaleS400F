import '../../core/logging/diagnostic_logger.dart';
import '../../data/db/database_backup_service.dart';
import '../../data/repositories/measurement_repository.dart';
import '../ble_protocol/measurement_deduplicator.dart';
import '../models/measurement.dart';
import 'history_importer.dart';

/// Orquestador seguro de importaciones:
/// 1. Previsualiza ("X nuevos, Y duplicados omitidos, Z errores")
/// 2. Crea backup automático SQLite antes de confirmar (ADR-002)
/// 3. Persiste sin re-subir histórico antiguo a Health Connect.
class ImportOrchestrator {
  ImportOrchestrator({
    required this.repository,
    required this.backupService,
    required this.logger,
    MeasurementDeduplicator? deduplicator,
  }) : _deduplicator = deduplicator ?? const MeasurementDeduplicator();

  final MeasurementRepository repository;
  final DatabaseBackupService backupService;
  final DiagnosticLogger logger;
  final MeasurementDeduplicator _deduplicator;

  Future<ImportPreview> buildPreview({
    required String userId,
    required ParsedImportBatch parsed,
  }) async {
    final existing = await repository.watchActiveMeasurements(userId).first;
    final runningList = List<Measurement>.from(existing);
    final newItems = <Measurement>[];
    var duplicates = 0;

    for (final m in parsed.measurements) {
      final decision = _deduplicator.evaluate(
        incoming: m,
        existing: runningList,
      );
      if (decision.action == DedupAction.skipDuplicate ||
          decision.measurement == null) {
        duplicates++;
      } else {
        newItems.add(decision.measurement!);
        runningList.add(decision.measurement!);
      }
    }

    return ImportPreview(
      sourceLabel: parsed.sourceLabel,
      newItems: newItems,
      duplicatesSkipped: duplicates,
      errors: parsed.errors,
    );
  }

  /// Ejecuta la importación confirmada tras crear un backup automático previo.
  /// Si el backup previo falla, aborta la importación para proteger la BD.
  Future<int> commitImport(ImportPreview preview) async {
    if (preview.newItems.isEmpty) return 0;

    try {
      await backupService.createBackup(reason: 'pre_import');
    } catch (e) {
      logger.error(
        'Import',
        'Importación abortada: no se pudo crear el backup previo de SQLite: $e',
      );
      rethrow;
    }

    await repository.insertBatch(preview.newItems);
    logger.info(
      'Import',
      'Importación confirmada (${preview.sourceLabel}): '
          '${preview.newItems.length} nuevos, ${preview.duplicatesSkipped} duplicados omitidos, '
          '${preview.errors.length} errores.',
    );
    return preview.newItems.length;
  }
}
