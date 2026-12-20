import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/measurement.dart';

/// Exportador en 1 clic a Excel (`.xlsx` con hoja de mediciones + hoja resumen
/// mensual) y `.csv` (UTF-8 con BOM).
class DataExporter {
  const DataExporter();

  String buildCsvString(List<Measurement> measurements) {
    final sorted = measurements.where((m) => !m.isDeleted).toList()
      ..sort((a, b) => a.measuredAtUtc.compareTo(b.measuredAtUtc));

    final sb = StringBuffer('\uFEFF');
    sb.writeln(
      'measured_at_utc,weight_kg,bmi,fat_percent,fat_mass_kg,muscle_mass_kg,'
      'fat_free_mass_kg,water_percent,bone_mass_kg,visceral_fat,protein_percent,'
      'bmr_kcal_day,heart_rate_bpm,metabolic_age_years,body_type,body_score,'
      'impedance_50khz_ohm,impedance_250khz_ohm,impedance_ratio,capture_source,'
      'is_outlier,tags,note',
    );

    for (final m in sorted) {
      final row = [
        m.measuredAtUtc.toUtc().toIso8601String(),
        m.weightKg.toStringAsFixed(1),
        m.bmi?.toStringAsFixed(1) ?? '',
        m.fatPercent?.toStringAsFixed(1) ?? '',
        m.fatMassKg?.toStringAsFixed(1) ?? '',
        m.muscleMassKg?.toStringAsFixed(1) ?? '',
        m.fatFreeMassKg?.toStringAsFixed(1) ?? '',
        m.waterPercent?.toStringAsFixed(1) ?? '',
        m.boneMassKg?.toStringAsFixed(2) ?? '',
        m.visceralFat?.toStringAsFixed(1) ?? '',
        m.proteinPercent?.toStringAsFixed(1) ?? '',
        m.bmrKcalDay?.toString() ?? '',
        m.heartRateBpm?.toString() ?? '',
        m.metabolicAgeYears?.toString() ?? '',
        _csvEscape(m.bodyTypeName ?? ''),
        m.bodyScore?.toString() ?? '',
        m.impedance50khzOhm?.toStringAsFixed(1) ?? '',
        m.impedance250khzOhm?.toStringAsFixed(1) ?? '',
        m.computedImpedanceRatio?.toStringAsFixed(3) ?? '',
        m.captureSource.wire,
        m.isOutlier ? 'true' : 'false',
        _csvEscape(m.tags.join('|')),
        _csvEscape(m.note ?? ''),
      ];
      sb.writeln(row.join(','));
    }
    return sb.toString();
  }

  Uint8List buildXlsxBytes(List<Measurement> measurements) {
    final sorted = measurements.where((m) => !m.isDeleted).toList()
      ..sort((a, b) => a.measuredAtUtc.compareTo(b.measuredAtUtc));

    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != 'Mediciones') {
      excel.rename(defaultSheet, 'Mediciones');
    }

    final sheet = excel['Mediciones'];
    sheet.appendRow([
      TextCellValue('Fecha (UTC)'),
      TextCellValue('Peso (kg)'),
      TextCellValue('IMC'),
      TextCellValue('% Grasa'),
      TextCellValue('Masa Grasa (kg)'),
      TextCellValue('Músculo (kg)'),
      TextCellValue('Agua (%)'),
      TextCellValue('Hueso (kg)'),
      TextCellValue('Grasa Visceral'),
      TextCellValue('Proteína (%)'),
      TextCellValue('TMB (kcal)'),
      TextCellValue('FC (bpm)'),
      TextCellValue('Edad Metabólica'),
      TextCellValue('Body Type'),
      TextCellValue('Body Score'),
      TextCellValue('Imp. 50 kHz (Ω)'),
      TextCellValue('Imp. 250 kHz (Ω)'),
      TextCellValue('Ratio 250/50'),
      TextCellValue('Origen'),
      TextCellValue('Etiquetas'),
      TextCellValue('Nota'),
    ]);

    final byMonth = <String, List<Measurement>>{};
    for (final m in sorted) {
      final monthKey = DateFormat('yyyy-MM').format(m.measuredAtUtc.toLocal());
      byMonth.putIfAbsent(monthKey, () => []).add(m);

      sheet.appendRow([
        TextCellValue(m.measuredAtUtc.toUtc().toIso8601String()),
        DoubleCellValue(m.weightKg),
        m.bmi != null ? DoubleCellValue(m.bmi!) : TextCellValue(''),
        m.fatPercent != null
            ? DoubleCellValue(m.fatPercent!)
            : TextCellValue(''),
        m.fatMassKg != null ? DoubleCellValue(m.fatMassKg!) : TextCellValue(''),
        m.muscleMassKg != null
            ? DoubleCellValue(m.muscleMassKg!)
            : TextCellValue(''),
        m.waterPercent != null
            ? DoubleCellValue(m.waterPercent!)
            : TextCellValue(''),
        m.boneMassKg != null
            ? DoubleCellValue(m.boneMassKg!)
            : TextCellValue(''),
        m.visceralFat != null
            ? DoubleCellValue(m.visceralFat!)
            : TextCellValue(''),
        m.proteinPercent != null
            ? DoubleCellValue(m.proteinPercent!)
            : TextCellValue(''),
        m.bmrKcalDay != null ? IntCellValue(m.bmrKcalDay!) : TextCellValue(''),
        m.heartRateBpm != null
            ? IntCellValue(m.heartRateBpm!)
            : TextCellValue(''),
        m.metabolicAgeYears != null
            ? IntCellValue(m.metabolicAgeYears!)
            : TextCellValue(''),
        TextCellValue(m.bodyTypeName ?? ''),
        m.bodyScore != null ? IntCellValue(m.bodyScore!) : TextCellValue(''),
        m.impedance50khzOhm != null
            ? DoubleCellValue(m.impedance50khzOhm!)
            : TextCellValue(''),
        m.impedance250khzOhm != null
            ? DoubleCellValue(m.impedance250khzOhm!)
            : TextCellValue(''),
        m.computedImpedanceRatio != null
            ? DoubleCellValue(m.computedImpedanceRatio!)
            : TextCellValue(''),
        TextCellValue(m.captureSource.label),
        TextCellValue(m.tags.join(', ')),
        TextCellValue(m.note ?? ''),
      ]);
    }

    // Hoja 2: Resumen Mensual
    final summarySheet = excel['Resumen Mensual'];
    summarySheet.appendRow([
      TextCellValue('Mes'),
      TextCellValue('Pesajes'),
      TextCellValue('Peso Medio (kg)'),
      TextCellValue('Peso Mín (kg)'),
      TextCellValue('Peso Máx (kg)'),
      TextCellValue('% Grasa Medio'),
      TextCellValue('Músculo Medio (kg)'),
      TextCellValue('Body Score Medio'),
    ]);

    final months = byMonth.keys.toList()..sort();
    for (final month in months) {
      final list = byMonth[month]!;
      final weights = list.map((m) => m.weightKg).toList();
      final avgW = weights.reduce((a, b) => a + b) / weights.length;
      final minW = weights.reduce((a, b) => a < b ? a : b);
      final maxW = weights.reduce((a, b) => a > b ? a : b);

      final fats = list.map((m) => m.fatPercent).whereType<double>().toList();
      final muscles = list
          .map((m) => m.muscleMassKg)
          .whereType<double>()
          .toList();
      final scores = list.map((m) => m.bodyScore).whereType<int>().toList();

      summarySheet.appendRow([
        TextCellValue(month),
        IntCellValue(list.length),
        DoubleCellValue(double.parse(avgW.toStringAsFixed(2))),
        DoubleCellValue(minW),
        DoubleCellValue(maxW),
        fats.isNotEmpty
            ? DoubleCellValue(
                double.parse(
                  (fats.reduce((a, b) => a + b) / fats.length).toStringAsFixed(
                    1,
                  ),
                ),
              )
            : TextCellValue(''),
        muscles.isNotEmpty
            ? DoubleCellValue(
                double.parse(
                  (muscles.reduce((a, b) => a + b) / muscles.length)
                      .toStringAsFixed(1),
                ),
              )
            : TextCellValue(''),
        scores.isNotEmpty
            ? DoubleCellValue(
                double.parse(
                  (scores.reduce((a, b) => a + b) / scores.length)
                      .toStringAsFixed(1),
                ),
              )
            : TextCellValue(''),
      ]);
    }

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? const []);
  }

  Future<String> saveToDocuments({
    required String fileName,
    required List<int> bytes,
    String? customPath,
  }) async {
    String targetPath;
    if (customPath != null && customPath.isNotEmpty) {
      targetPath = customPath;
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final exportDir = Directory(p.join(dir.path, 'ScaleS400F_Exports'));
      if (!exportDir.existsSync()) {
        exportDir.createSync(recursive: true);
      }
      targetPath = p.join(exportDir.path, fileName);
    }
    final file = File(targetPath);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> saveCsvToDocuments(
    List<Measurement> measurements, {
    String? customPath,
  }) {
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final csv = buildCsvString(measurements);
    return saveToDocuments(
      fileName: 'scales400_export_$stamp.csv',
      bytes: utf8.encode(csv),
      customPath: customPath,
    );
  }

  Future<String> saveXlsxToDocuments(
    List<Measurement> measurements, {
    String? customPath,
  }) {
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final bytes = buildXlsxBytes(measurements);
    return saveToDocuments(
      fileName: 'scales400_export_$stamp.xlsx',
      bytes: bytes,
      customPath: customPath,
    );
  }

  static String _csvEscape(String s) {
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }
}
