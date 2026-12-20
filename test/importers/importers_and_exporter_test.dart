import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/data/export/data_exporter.dart';
import 'package:scale_s400_local/domain/importers/universal_spreadsheet_importer.dart';
import 'package:scale_s400_local/domain/importers/xiaomi_export_importer.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';

void main() {
  final profile = UserProfile(
    uuid: 'u-imp',
    name: 'Importer Test',
    sex: Sex.male,
    birthDate: DateTime.utc(1992, 6, 15),
    heightCm: 178,
    updatedAtUtc: DateTime.utc(2026, 12, 20),
  );

  test('parses European semicolon CSV with comma decimals', () {
    const csvText =
        'Fecha;Peso;Grasa;Imp 50kHz;Imp 250kHz;Nota\n'
        '20/12/2026 07:45;76,4;17,2;485,5;431,0;Ayunas\n'
        '19/12/2026 07:30;76,8;17,5;488,0;433,2;Normal\n';

    const importer = UniversalSpreadsheetImporter();
    final batch = importer.parseBytes(
      bytes: utf8.encode(csvText),
      fileName: 'historico_eu.csv',
      profile: profile,
    );

    expect(batch.errors, isEmpty);
    expect(batch.measurements.length, 2);
    expect(batch.measurements.first.weightKg, 76.4);
    expect(batch.measurements.first.fatPercent, 17.2);
    expect(batch.measurements.first.impedance50khzOhm, 485.5);
    expect(batch.measurements.first.impedance250khzOhm, 431.0);
  });

  test('parses Xiaomi GDPR JSON with nested Value string', () {
    final jsonStr = jsonEncode([
      {
        'Key': 'weight',
        'Time': 1790000000,
        'Value': jsonEncode({
          'weight': 75.8,
          'bmi': 23.9,
          'fatRate': 16.8,
          'muscle': 59.8,
          'bodyScore': 86,
        }),
      },
    ]);

    const importer = XiaomiExportImporter();
    final batch = importer.parseBytes(
      bytes: utf8.encode(jsonStr),
      fileName: 'xiaomi_body.json',
      profile: profile,
    );

    expect(batch.errors, isEmpty);
    expect(batch.measurements.length, 1);
    expect(batch.measurements.first.weightKg, 75.8);
    expect(batch.measurements.first.fatPercent, 16.8);
    expect(batch.measurements.first.bodyScore, 86);
  });

  test('exports 2-sheet Excel (.xlsx) and re-imports cleanly', () {
    const exporter = DataExporter();
    final items = [
      Measurement(
        uuid: 'e-1',
        userId: profile.uuid,
        measuredAtUtc: DateTime.utc(2026, 11, 15, 8, 0),
        updatedAtUtc: DateTime.utc(2026, 11, 15, 8, 0),
        sourceDeviceId: 'pc',
        captureSource: CaptureSource.mock,
        evaluationSource: EvaluationSource.scaleNative,
        weightKg: 77.5,
        fatPercent: 18.0,
        impedance50khzOhm: 490.0,
        impedance250khzOhm: 435.0,
        bodyScore: 82,
      ),
      Measurement(
        uuid: 'e-2',
        userId: profile.uuid,
        measuredAtUtc: DateTime.utc(2026, 12, 20, 8, 0),
        updatedAtUtc: DateTime.utc(2026, 12, 20, 8, 0),
        sourceDeviceId: 'pc',
        captureSource: CaptureSource.mock,
        evaluationSource: EvaluationSource.scaleNative,
        weightKg: 76.2,
        fatPercent: 17.1,
        impedance50khzOhm: 484.0,
        impedance250khzOhm: 429.0,
        bodyScore: 85,
      ),
    ];

    final bytes = exporter.buildXlsxBytes(items);
    final decoded = Excel.decodeBytes(bytes);
    expect(decoded.tables.keys, containsAll(['Mediciones', 'Resumen Mensual']));
    expect(
      decoded.tables['Resumen Mensual']!.rows.length,
      3,
    ); // header + 2 months

    const importer = UniversalSpreadsheetImporter();
    final reimported = importer.parseBytes(
      bytes: bytes,
      fileName: 'export.xlsx',
      profile: profile,
    );
    expect(reimported.errors, isEmpty);
    expect(reimported.measurements.length, 2);
    expect(reimported.measurements.last.weightKg, 76.2);
  });
}
