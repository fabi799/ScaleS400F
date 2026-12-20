import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../models/measurement.dart';
import '../models/user_profile.dart';
import 'history_importer.dart';
import 'universal_spreadsheet_importer.dart';

/// Importador oficial para exportaciones RGPD de Xiaomi Smart Home /
/// Mi Fitness / Zepp Life (`.csv` y `.json`).
class XiaomiExportImporter implements HistoryImporter {
  const XiaomiExportImporter();

  @override
  String get importerName => 'Xiaomi Smart Home / Mi Fitness / Zepp Life';

  @override
  ParsedImportBatch parseBytes({
    required List<int> bytes,
    required String fileName,
    required UserProfile profile,
    ColumnMapping? overrideMapping,
  }) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.json')) {
      return _parseJson(bytes, profile);
    }
    // Para CSV Xiaomi (BODY_*.csv o exportaciones Zepp Life/Mi Fitness)
    // reutilizamos el motor universal con alias Xiaomi integrados.
    final universal = const UniversalSpreadsheetImporter().parseBytes(
      bytes: bytes,
      fileName: fileName,
      profile: profile,
      overrideMapping: overrideMapping,
    );
    return ParsedImportBatch(
      sourceLabel: 'Xiaomi CSV ($fileName)',
      headers: universal.headers,
      measurements: universal.measurements,
      errors: universal.errors,
      suggestedMapping: universal.suggestedMapping,
    );
  }

  ParsedImportBatch _parseJson(List<int> bytes, UserProfile profile) {
    final text = utf8.decode(bytes, allowMalformed: true).trim();
    final measurements = <Measurement>[];
    final errors = <ImportRowError>[];
    const uuid = Uuid();

    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (e) {
      return ParsedImportBatch(
        sourceLabel: 'Xiaomi JSON',
        headers: const [],
        measurements: const [],
        errors: [ImportRowError(rowNumber: 1, reason: 'JSON inválido: $e')],
      );
    }

    List<dynamic> items;
    if (decoded is List<dynamic>) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      items =
          (decoded['data'] ??
                  decoded['records'] ??
                  decoded['items'] ??
                  [decoded])
              as List<dynamic>;
    } else {
      items = const [];
    }

    for (var i = 0; i < items.length; i++) {
      final raw = items[i];
      if (raw is! Map<String, dynamic>) {
        errors.add(
          ImportRowError(rowNumber: i + 1, reason: 'Objeto no válido'),
        );
        continue;
      }

      // Soportar formato Mi Fitness RGPD: {"Key":"weight","Time":...,"Value":"{\"weight\":...}"}
      var map = raw;
      if (raw['Value'] is String) {
        try {
          final inner = jsonDecode(raw['Value'] as String);
          if (inner is Map<String, dynamic>) {
            map = {...raw, ...inner};
          }
        } catch (_) {}
      }

      final dt = ImportParsingUtils.parseDateTimeUtc(
        map['time'] ??
            map['Time'] ??
            map['timestamp'] ??
            map['date'] ??
            map['measured_at'] ??
            map['measured_at_utc'],
      );
      final weight = ImportParsingUtils.parseDouble(
        map['weight'] ?? map['weight_kg'] ?? map['Weight'],
      );

      if (dt == null || weight == null || weight < 10 || weight > 300) {
        errors.add(
          ImportRowError(
            rowNumber: i + 1,
            reason: 'Falta fecha válida o peso en rango (10–300 kg)',
          ),
        );
        continue;
      }

      final imp50 = ImportParsingUtils.parseDouble(
        map['impedance_50khz_ohm'] ?? map['impedance'] ?? map['low_impedance'],
      );
      final imp250 = ImportParsingUtils.parseDouble(
        map['impedance_250khz_ohm'] ?? map['high_impedance'],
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
          sourceDeviceId: 'import-xiaomi-json',
          captureSource: CaptureSource.imported,
          evaluationSource: EvaluationSource.imported,
          weightKg: weight,
          bmi: ImportParsingUtils.parseDouble(map['bmi'] ?? map['BMI']),
          fatPercent: ImportParsingUtils.parseDouble(
            map['fatRate'] ??
                map['body_fat_rate'] ??
                map['fat_percent'] ??
                map['fat'],
          ),
          muscleMassKg: ImportParsingUtils.parseDouble(
            map['muscle'] ?? map['muscle_mass_kg'] ?? map['muscleRate'],
          ),
          waterPercent: ImportParsingUtils.parseDouble(
            map['water'] ?? map['waterRate'] ?? map['water_percent'],
          ),
          boneMassKg: ImportParsingUtils.parseDouble(
            map['boneMass'] ?? map['bone_mass_kg'] ?? map['bone'],
          ),
          visceralFat: ImportParsingUtils.parseDouble(
            map['visceralFat'] ?? map['visceral_fat'],
          ),
          proteinPercent: ImportParsingUtils.parseDouble(
            map['protein'] ?? map['protein_percent'],
          ),
          bmrKcalDay: ImportParsingUtils.parseInt(
            map['bmr'] ?? map['metabolicRate'] ?? map['bmr_kcal_day'],
          ),
          heartRateBpm: ImportParsingUtils.parseInt(
            map['heartRate'] ?? map['heart_rate_bpm'] ?? map['hr'],
          ),
          metabolicAgeYears: ImportParsingUtils.parseInt(
            map['metabolicAge'] ?? map['metabolic_age_years'],
          ),
          bodyScore: ImportParsingUtils.parseInt(
            map['bodyScore'] ?? map['body_score'],
          ),
          impedance50khzOhm: imp50,
          impedance250khzOhm: imp250,
          impedanceRatio: ratio,
          note: map['note']?.toString(),
        ),
      );
    }

    return ParsedImportBatch(
      sourceLabel: 'Xiaomi JSON',
      headers: const ['time', 'weight', 'fatRate', 'muscle', 'water', 'bmi'],
      measurements: measurements,
      errors: errors,
    );
  }
}
