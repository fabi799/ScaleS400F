import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/ble_protocol/mibeacon_s400_parser.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_constants.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';

void main() {
  const mac = 'AA:BB:CC:DD:EE:FF';
  final bleKey = hexToBytes('0123456789abcdef0123456789abcdef');
  final wrongKey = hexToBytes('ffffffffffffffffffffffffffffffff');

  test(
    'decodes encrypted MiBeacon v5 packets for 50kHz and 250kHz impedances',
    () {
      // Paquete 1: peso + HR + impedancia 50 kHz
      final adv1 = MiBeaconS400Parser.encryptAdvertisementForTest(
        mac: mac,
        bleKey: bleKey,
        profileId: 1,
        weightKg: 76.5,
        heartRateBpm: 68,
        impedanceOhm: 489.5,
        frameCounter: 10,
      );

      final r1 = MiBeaconS400Parser.decodeAdvertisement(
        serviceData: adv1,
        mac: mac,
        bleKey: bleKey,
      );
      expect(r1, isNotNull);
      expect(r1!.weightKg, closeTo(76.5, 0.05));
      expect(r1.heartRateBpm, 68);
      expect(r1.impedance50khzOhm, closeTo(489.5, 0.05));
      expect(r1.impedance250khzOhm, isNull);
      expect(r1.isStabilized, isFalse);

      // Paquete 2: mass=0, hr=0 + impedancia 250 kHz -> estabilizado
      final adv2 = MiBeaconS400Parser.encryptAdvertisementForTest(
        mac: mac,
        bleKey: bleKey,
        profileId: 1,
        weightKg: 0.0,
        impedanceOhm: 444.7,
        frameCounter: 11,
      );
      final r2 = MiBeaconS400Parser.decodeAdvertisement(
        serviceData: adv2,
        mac: mac,
        bleKey: bleKey,
      );
      expect(r2, isNotNull);
      expect(r2!.weightKg, isNull);
      expect(r2.impedance50khzOhm, isNull);
      expect(r2.impedance250khzOhm, closeTo(444.7, 0.05));
      expect(r2.isStabilized, isTrue);

      // Clave errónea -> null
      final bad = MiBeaconS400Parser.decodeAdvertisement(
        serviceData: adv1,
        mac: mac,
        bleKey: wrongKey,
      );
      expect(bad, isNull);

      // M-01: mass=0 con HR presente (>0) e impedancia -> sigue siendo 250 kHz
      final adv2WithHr = MiBeaconS400Parser.encryptAdvertisementForTest(
        mac: mac,
        bleKey: bleKey,
        profileId: 1,
        weightKg: 0.0,
        heartRateBpm: 72,
        impedanceOhm: 441.2,
        frameCounter: 12,
      );
      final r2Hr = MiBeaconS400Parser.decodeAdvertisement(
        serviceData: adv2WithHr,
        mac: mac,
        bleKey: bleKey,
      );
      expect(r2Hr, isNotNull);
      expect(r2Hr!.weightKg, isNull);
      expect(r2Hr.heartRateBpm, 72);
      expect(r2Hr.impedance50khzOhm, isNull);
      expect(r2Hr.impedance250khzOhm, closeTo(441.2, 0.05));
      expect(r2Hr.isStabilized, isTrue);
    },
  );

  test(
    'PassiveS400Accumulator combines 2 packets into complete Measurement',
    () {
      final profile = UserProfile(
        uuid: 'u-1',
        name: 'Tester',
        sex: Sex.male,
        birthDate: DateTime.utc(1992, 6, 15),
        heightCm: 178,
        updatedAtUtc: DateTime.utc(2026, 12, 20),
      );
      final acc = PassiveS400Accumulator();

      acc.addReading(
        const MiBeaconS400Reading(
          frameCounter: 10,
          productId: 0x30D9,
          weightKg: 76.5,
          heartRateBpm: 68,
          impedance50khzOhm: 489.5,
        ),
      );
      expect(acc.isReady, isFalse);

      acc.addReading(
        const MiBeaconS400Reading(
          frameCounter: 11,
          productId: 0x30D9,
          impedance250khzOhm: 444.7,
          isStabilized: true,
        ),
      );
      expect(acc.isReady, isTrue);

      final m = acc.buildMeasurement(
        profile: profile,
        sourceDeviceId: 'android-ble',
      );
      expect(m, isNotNull);
      expect(m!.captureSource, CaptureSource.blePassive);
      expect(m.weightKg, 76.5);
      expect(m.heartRateBpm, 68);
      expect(m.impedance50khzOhm, 489.5);
      expect(m.impedance250khzOhm, 444.7);
      expect(m.impedanceRatio, closeTo(444.7 / 489.5, 0.002));
      expect(m.fatPercent, isNotNull);
    },
  );
}
