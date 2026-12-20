import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:uuid/uuid.dart';

import '../models/measurement.dart';
import '../models/user_profile.dart';
import 'history_importer.dart';

/// Importador universal `.csv` (delimitador `,` o `;` y decimales europeos)
/// y `.xlsx` con autodetección + mapeo manual de columnas.
class UniversalSpreadsheetImporter implements HistoryImporter {
  const UniversalSpreadsheetImporter();

  @override
  String get importerName => 'Universal CSV / Excel (.xlsx)';

  static String generateTemplateCsv() {
    return '\uFEFF'
        'measured_at_utc,weight_kg,fat_percent,muscle_mass_kg,water_percent,'
        'bone_mass_kg,visceral_fat,bmr_kcal_day,bmi,heart_rate_bpm,'
        'impedance_50khz_ohm,impedance_250khz_ohm,note\n'
        '2026-12-20T07:30:00Z,76.4,17.2,59.5,58.1,3.3,7,1720,24.1,62,485.0,430.5,Ayunas\n';
  }

  @override
  ParsedImportBatch parseBytes({
    required List<int> bytes,
    required String fileName,
    required UserProfile profile,
    ColumnMapping? overrideMapping,
  }) {
    final lower = fileName.toLowerCase();
    final rows = lower.endsWith('.xlsx')
        ? _readXlsxRows(bytes)
        : _readCsvRows(bytes);

    if (rows.isEmpty) {
      return ParsedImportBatch(
        sourceLabel: fileName,
        headers: const [],
        measurements: const [],
        errors: const [
          ImportRowError(rowNumber: 1, reason: 'El archivo está vacío.'),
        ],
      );
    }

    final headers = rows.first
        .map((c) => c.toString().replaceFirst('\uFEFF', '').trim())
        .toList();
    final mapping = overrideMapping ?? autoDetectMapping(headers);

    final colIdx = <String, int>{};
    for (var i = 0; i < headers.length; i++) {
      colIdx[headers[i]] = i;
    }

    Object? cell(List<Object?> row, String? name) {
      if (name == null) return null;
      final idx = colIdx[name];
      if (idx == null || idx >= row.length) return null;
      return row[idx];
    }

    final measurements = <Measurement>[];
    final errors = <ImportRowError>[];
    const uuid = Uuid();

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.every((c) => c == null || c.toString().trim().isEmpty)) continue;

      final dt = ImportParsingUtils.parseDateTimeUtc(
        cell(row, mapping.dateColumn),
      );
      final weight = ImportParsingUtils.parseDouble(
        cell(row, mapping.weightColumn),
      );

      if (dt == null || weight == null || weight < 10 || weight > 300) {
        errors.add(
          ImportRowError(
            rowNumber: r + 1,
            reason: 'Fecha o peso inválido (debe estar entre 10 y 300 kg).',
          ),
        );
        continue;
      }

      final imp50 = ImportParsingUtils.parseDouble(
        cell(row, mapping.imp50Column),
      );
      final imp250 = ImportParsingUtils.parseDouble(
        cell(row, mapping.imp250Column),
      );
      final ratio = (imp50 != null && imp50 > 0 && imp250 != null)
          ? double.parse((imp250 / imp50).toStringAsFixed(3))
          : null;

      measurements.add(
        Measurement(
          uuid: uuid.v4(),
          userId: profile.uuid,
          measuredAtUtc: dt,
          updatedAtUtc: DateTime.now().toUtc(),
          sourceDeviceId: 'import-file',
          captureSource: CaptureSource.imported,
          evaluationSource: EvaluationSource.imported,
          weightKg: weight,
          bmi: ImportParsingUtils.parseDouble(cell(row, mapping.bmiColumn)),
          fatPercent: ImportParsingUtils.parseDouble(
            cell(row, mapping.fatPercentColumn),
          ),
          muscleMassKg: ImportParsingUtils.parseDouble(
            cell(row, mapping.muscleMassColumn),
          ),
          waterPercent: ImportParsingUtils.parseDouble(
            cell(row, mapping.waterPercentColumn),
          ),
          boneMassKg: ImportParsingUtils.parseDouble(
            cell(row, mapping.boneMassColumn),
          ),
          visceralFat: ImportParsingUtils.parseDouble(
            cell(row, mapping.visceralFatColumn),
          ),
          bmrKcalDay: ImportParsingUtils.parseInt(cell(row, mapping.bmrColumn)),
          heartRateBpm: ImportParsingUtils.parseInt(
            cell(row, mapping.heartRateColumn),
          ),
          impedance50khzOhm: imp50,
          impedance250khzOhm: imp250,
          impedanceRatio: ratio,
          note: cell(row, mapping.noteColumn)?.toString().trim().isEmpty == true
              ? null
              : cell(row, mapping.noteColumn)?.toString().trim(),
        ),
      );
    }

    return ParsedImportBatch(
      sourceLabel: fileName,
      headers: headers,
      measurements: measurements,
      errors: errors,
      suggestedMapping: mapping,
    );
  }

  static ColumnMapping autoDetectMapping(List<String> headers) {
    String? find(List<String> aliases) {
      for (final h in headers) {
        final norm = h.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
        for (final a in aliases) {
          if (norm == a || norm.contains(a)) return h;
        }
      }
      return null;
    }

    return ColumnMapping(
      dateColumn: find([
        'measuredatutc',
        'measuredat',
        'timestamp',
        'datetime',
        'fecha',
        'time',
        'date',
      ]),
      weightColumn: find(['weightkg', 'weight', 'peso', 'masa']),
      fatPercentColumn: find([
        'fatpercent',
        'fatrate',
        'bodyfat',
        'grasa%',
        'grasa',
        'fat',
      ]),
      muscleMassColumn: find(['musclemass', 'musculo', 'muscle']),
      waterPercentColumn: find(['waterpercent', 'waterrate', 'agua', 'water']),
      boneMassColumn: find(['bonemass', 'hueso', 'bone']),
      visceralFatColumn: find(['visceralfat', 'visceral']),
      bmrColumn: find(['bmrkcal', 'metabolicrate', 'bmr', 'tmb']),
      bmiColumn: find(['bmi', 'imc']),
      heartRateColumn: find(['heartrate', 'pulso', 'bpm', 'fc']),
      imp50Column: find(['impedance50khz', '50khz', 'impedance']),
      imp250Column: find(['impedance250khz', '250khz']),
      noteColumn: find(['note', 'nota', 'comment']),
    );
  }

  List<List<Object?>> _readCsvRows(List<int> bytes) {
    final text = utf8.decode(bytes, allowMalformed: true);
    final firstLine = text.split(RegExp(r'\r?\n')).first;
    final semicolonCount = ';'.allMatches(firstLine).length;
    final commaCount = ','.allMatches(firstLine).length;
    final delimiter = semicolonCount > commaCount ? ';' : ',';

    final codec = Csv(fieldDelimiter: delimiter);
    return codec
        .decode(text)
        .map((row) => row.map<Object?>((e) => e).toList())
        .toList();
  }

  List<List<Object?>> _readXlsxRows(List<int> bytes) {
    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) return const [];
    final sheetName = excel.tables.containsKey('Mediciones')
        ? 'Mediciones'
        : excel.tables.keys.first;
    final sheet = excel.tables[sheetName]!;
    return sheet.rows
        .map((row) => row.map<Object?>((cell) => cell?.value).toList())
        .toList();
  }
}
