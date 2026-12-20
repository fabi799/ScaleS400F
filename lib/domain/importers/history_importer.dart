import '../models/measurement.dart';
import '../models/user_profile.dart';

class ImportRowError {
  const ImportRowError({required this.rowNumber, required this.reason});

  final int rowNumber;
  final String reason;
}

class ColumnMapping {
  const ColumnMapping({
    this.dateColumn,
    this.weightColumn,
    this.fatPercentColumn,
    this.muscleMassColumn,
    this.waterPercentColumn,
    this.boneMassColumn,
    this.visceralFatColumn,
    this.bmrColumn,
    this.bmiColumn,
    this.heartRateColumn,
    this.imp50Column,
    this.imp250Column,
    this.noteColumn,
  });

  final String? dateColumn;
  final String? weightColumn;
  final String? fatPercentColumn;
  final String? muscleMassColumn;
  final String? waterPercentColumn;
  final String? boneMassColumn;
  final String? visceralFatColumn;
  final String? bmrColumn;
  final String? bmiColumn;
  final String? heartRateColumn;
  final String? imp50Column;
  final String? imp250Column;
  final String? noteColumn;
}

class ParsedImportBatch {
  const ParsedImportBatch({
    required this.sourceLabel,
    required this.headers,
    required this.measurements,
    required this.errors,
    this.suggestedMapping,
  });

  final String sourceLabel;
  final List<String> headers;
  final List<Measurement> measurements;
  final List<ImportRowError> errors;
  final ColumnMapping? suggestedMapping;
}

class ImportPreview {
  const ImportPreview({
    required this.sourceLabel,
    required this.newItems,
    required this.duplicatesSkipped,
    required this.errors,
  });

  final String sourceLabel;
  final List<Measurement> newItems;
  final int duplicatesSkipped;
  final List<ImportRowError> errors;
}

abstract class HistoryImporter {
  String get importerName;

  ParsedImportBatch parseBytes({
    required List<int> bytes,
    required String fileName,
    required UserProfile profile,
    ColumnMapping? overrideMapping,
  });
}

/// Helpers compartidos para parseo robusto de decimales europeos y fechas.
class ImportParsingUtils {
  const ImportParsingUtils._();

  static double? parseDouble(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    final s = raw.toString().trim().replaceAll(' ', '');
    if (s.isEmpty || s == '-' || s.toLowerCase() == 'null') return null;
    // Soportar decimales europeos (ej. "76,4" -> "76.4")
    final normalized = s.contains(',') && !s.contains('.')
        ? s.replaceAll(',', '.')
        : s.replaceAll(',', '');
    return double.tryParse(normalized);
  }

  static int? parseInt(Object? raw) {
    final d = parseDouble(raw);
    return d?.round();
  }

  static DateTime? parseDateTimeUtc(Object? raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw.toUtc();
    final s = raw.toString().trim();
    if (s.isEmpty) return null;

    // Unix timestamp en segundos o milisegundos
    final asInt = int.tryParse(s);
    if (asInt != null) {
      if (asInt > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(asInt, isUtc: true);
      }
      if (asInt > 1000000000) {
        return DateTime.fromMillisecondsSinceEpoch(asInt * 1000, isUtc: true);
      }
    }

    // ISO-8601 o "YYYY-MM-DD HH:MM:SS"
    final isoCandidate = s.contains(' ') && !s.contains('T')
        ? s.replaceFirst(' ', 'T')
        : s;
    final iso = DateTime.tryParse(isoCandidate);
    if (iso != null) return iso.toUtc();

    // Formato europeo dd/MM/yyyy [HH:mm[:ss]]
    final euMatch = RegExp(
      r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(s);
    if (euMatch != null) {
      final d = int.parse(euMatch.group(1)!);
      final mo = int.parse(euMatch.group(2)!);
      final y = int.parse(euMatch.group(3)!);
      final h = int.tryParse(euMatch.group(4) ?? '') ?? 8;
      final mi = int.tryParse(euMatch.group(5) ?? '') ?? 0;
      final sec = int.tryParse(euMatch.group(6) ?? '') ?? 0;
      return DateTime(y, mo, d, h, mi, sec).toUtc();
    }

    return null;
  }
}
