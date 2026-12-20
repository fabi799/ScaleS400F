import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/ble_protocol/miot_protocol.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_constants.dart';
import 'package:scale_s400_local/domain/body_composition/body_composition_calculator.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';

void main() {
  const realFw211Record =
      '9,123456789,1,1,1027,85,0,1792800837,308,673,471,38,18,177,349,317,700,'
      '-116,-327,-211,9,1906,4,38,75,655,37,316,711,483,182,4895,4447';

  test(
    'buildRequestOfflineData matches exact verified wire bytes for tid=1',
    () {
      final req = MiotProtocol.buildRequestOfflineData(1);
      expect(bytesToHex(req), '0e20010005090100010400011000');
    },
  );

  test(
    'parses real anonymized 33-field S400 fw 2.1.1_0006 record accurately',
    () {
      final records = S400StoredRecord.parseRecords(realFw211Record);
      expect(records.length, 1);

      final r = records.first;
      expect(r.index, 9);
      expect(r.profileSlot, 1);
      expect(r.weightKg, 102.7);
      expect(r.heartRateBpm, 85);
      expect(r.deviceTimestamp, 1792800837);
      expect(r.impedance50khzOhm, 489.5);
      expect(r.impedance250khzOhm, 444.7);
      expect(r.fatPercent, 30.8);
      expect(r.fatMassKg, 31.6);
      expect(r.muscleMassKg, 67.3);
      expect(r.waterPercent, 47.1);
      expect(r.boneMassKg, 3.8);
      expect(r.visceralFat, 18.0);
      expect(r.proteinPercent, 17.7);
      expect(r.bmi, 31.7);
      expect(r.bmrKcalDay, 1906);
      expect(r.metabolicAgeYears, 38);
      expect(r.bodyScore, 75);
      expect(r.bodyTypeCode, 4);
      expect(r.bodyTypeName, 'Obeso');
      expect(r.hasNativeBodyComp, isTrue);

      final profile = UserProfile(
        uuid: 'u-1',
        name: 'Tester',
        sex: Sex.male,
        birthDate: DateTime.utc(1988, 1, 1),
        heightCm: 180,
        updatedAtUtc: DateTime.utc(2026, 12, 20),
      );
      final m = r.toMeasurement(
        profile: profile,
        fallbackCalculator: const BodyCompositionCalculator(),
        sourceDeviceId: 'android-ble',
      );
      expect(m.captureSource, CaptureSource.bleGattOffline);
      expect(m.evaluationSource, EvaluationSource.scaleNative);
      expect(m.rawPayload, realFw211Record);
    },
  );

  test(
    'handles socks measurement (zero impedance) without bogus body comp',
    () {
      final parts = realFw211Record.split(',');
      parts[31] = '0';
      parts[32] = '0';
      final socksCsv = parts.join(',');

      final r = S400StoredRecord.parseRecord(socksCsv);
      expect(r, isNotNull);
      expect(r!.weightKg, 102.7);
      expect(r.impedance50khzOhm, isNull);
      expect(r.impedance250khzOhm, isNull);
      expect(r.hasNativeBodyComp, isFalse);
      expect(r.fatPercent, isNull);
      expect(r.bmi, 31.7);
    },
  );
}
