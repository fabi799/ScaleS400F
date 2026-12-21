import 'dart:async';

import '../../data/repositories/measurement_repository.dart';

class DiagnosticLogEntry {
  const DiagnosticLogEntry({
    required this.id,
    required this.timestampUtc,
    required this.category,
    required this.level,
    required this.messageSanitized,
  });

  final int id;
  final DateTime timestampUtc;
  final String category;
  final String level;
  final String messageSanitized;
}

/// Logger estructurado por categoría con sanitización automática (ADR-008).
class DiagnosticLogger {
  DiagnosticLogger(this._repo);

  final MeasurementRepository _repo;

  void info(String category, String message) {
    unawaited(
      _repo
          .appendDiagnosticLog(
            category: category,
            level: 'INFO',
            message: message,
          )
          .catchError((_) {}),
    );
  }

  void warning(String category, String message) {
    unawaited(
      _repo
          .appendDiagnosticLog(
            category: category,
            level: 'WARN',
            message: message,
          )
          .catchError((_) {}),
    );
  }

  void error(String category, String message) {
    unawaited(
      _repo
          .appendDiagnosticLog(
            category: category,
            level: 'ERROR',
            message: message,
          )
          .catchError((_) {}),
    );
  }
}
