import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/logging/diagnostic_logger.dart';
import 'package:scale_s400_local/core/security/secure_credentials_store.dart';
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/ble_protocol/after_weigh_in_logic.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';
import 'package:scale_s400_local/platform/ble_android/android_ble_s400_transport.dart';

void main() {
  group('C-01: AfterWeighInTriggerTracker & offline record splitting', () {
    test('does not trigger on first idle frameCounter; triggers only on counter change or weight > 0', () {
      final tracker = AfterWeighInTriggerTracker();
      final t0 = DateTime.utc(2026, 12, 21, 8, 0, 0);

      // Primer anuncio idle (counter=42): solo línea base, NO dispara espera
      tracker.observeAdvertisement(frameCounter: 42, now: t0);
      expect(tracker.weighInDetected, isFalse);
      expect(
        tracker.isReadyForGattRead(
          const Duration(seconds: 12),
          now: t0.add(const Duration(seconds: 30)),
        ),
        isFalse,
      );

      // Mismo counter repetido: sigue sin disparar
      tracker.observeAdvertisement(
        frameCounter: 42,
        now: t0.add(const Duration(seconds: 5)),
      );
      expect(tracker.weighInDetected, isFalse);

      // Cambio real de counter (42 -> 43): detecta pesaje y arma delay de 12 s
      final tChange = t0.add(const Duration(seconds: 10));
      tracker.observeAdvertisement(frameCounter: 43, now: tChange);
      expect(tracker.weighInDetected, isTrue);
      expect(
        tracker.isReadyForGattRead(
          const Duration(seconds: 12),
          now: tChange.add(const Duration(seconds: 11)),
        ),
        isFalse,
      );
      expect(
        tracker.isReadyForGattRead(
          const Duration(seconds: 12),
          now: tChange.add(const Duration(seconds: 12)),
        ),
        isTrue,
      );
    });

    test('triggers immediately on decoded weight > 0 even on first packet', () {
      final tracker = AfterWeighInTriggerTracker();
      final t0 = DateTime.utc(2026, 12, 21, 8, 0, 0);

      tracker.observeAdvertisement(
        frameCounter: 7,
        decodedWeightKg: 76.4,
        now: t0,
      );
      expect(tracker.weighInDetected, isTrue);
      expect(
        tracker.isReadyForGattRead(
          const Duration(seconds: 12),
          now: t0.add(const Duration(seconds: 12)),
        ),
        isTrue,
      );
    });

    test(
      'splits current weigh-in (±120s) and preserves all older offline records',
      () {
        final now = DateTime.utc(2026, 12, 21, 8, 0, 0);
        Measurement mk(String id, DateTime at, double weight) => Measurement(
          uuid: id,
          userId: 'u-1',
          measuredAtUtc: at,
          updatedAtUtc: at,
          sourceDeviceId: 'android-ble',
          captureSource: CaptureSource.bleGattOffline,
          evaluationSource: EvaluationSource.scaleNative,
          weightKg: weight,
        );

        final old1 = mk('old-1', now.subtract(const Duration(days: 2)), 77.2);
        final old2 = mk('old-2', now.subtract(const Duration(hours: 6)), 76.9);
        final current = mk(
          'curr-1',
          now.subtract(const Duration(seconds: 35)),
          76.4,
        );

        final split = splitCurrentAndBackfillRecords(
          records: [old2, current, old1],
          referenceUtc: now,
        );
        expect(split.current?.uuid, 'curr-1');
        expect(split.extraBackfill.map((m) => m.uuid).toSet(), {
          'old-1',
          'old-2',
        });

        // Si todos los registros son antiguos, current debe ser null y todos conservarse
        final onlyOld = splitCurrentAndBackfillRecords(
          records: [old1, old2],
          referenceUtc: now,
        );
        expect(onlyOld.current, isNull);
        expect(onlyOld.extraBackfill.length, 2);
      },
    );
  });

  group('C-02: Guest mode recalculation on AndroidBleS400Transport', () {
    test('recomputes body composition with guest profile instead of owner native values', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final repo = MeasurementRepository(db);
      final transport = AndroidBleS400Transport(
        credentialsStore: InMemoryCredentialsStore(),
        logger: DiagnosticLogger(repo),
      );

      try {
        final now = DateTime.utc(2026, 12, 21, 8, 0);
        // Medición capturada originalmente con evaluación nativa del propietario
        final ownerCaptured = Measurement(
          uuid: 'owner-cap-1',
          userId: 'owner-uuid',
          measuredAtUtc: now,
          updatedAtUtc: now,
          sourceDeviceId: 'android-ble',
          captureSource: CaptureSource.bleGattOffline,
          evaluationSource: EvaluationSource.scaleNative,
          weightKg: 65.0,
          bmi: 19.5,
          fatPercent: 12.0,
          bmrKcalDay: 1950,
          heartRateBpm: 66,
          impedance50khzOhm: 520.0,
          impedance250khzOhm: 460.0,
        );
        transport.setCapturedMeasurementForTest(ownerCaptured);

        final guestProfile = UserProfile(
          uuid: 'guest-temp',
          name: 'Invitado',
          sex: Sex.female,
          birthDate: DateTime.utc(1996, 1, 1),
          heightCm: 162,
          isGuest: true,
          updatedAtUtc: now,
        );

        final guestResult = await transport.finalizeWeighIn(
          profile: guestProfile,
          finalWeightKg: 65.0,
          tags: const ['Normal'],
        );

        expect(guestResult.userId, 'guest-temp');
        expect(guestResult.evaluationSource, EvaluationSource.formulaFallback);
        expect(guestResult.weightKg, 65.0);
        expect(guestResult.bmi, closeTo(24.8, 0.2));
        expect(guestResult.fatPercent, isNotNull);
        expect(guestResult.fatPercent, greaterThan(22.0));
        expect(guestResult.bmrKcalDay, isNot(1950));
        expect(guestResult.heartRateBpm, 66);
        expect(guestResult.impedance50khzOhm, 520.0);
        expect(guestResult.impedance250khzOhm, 460.0);
      } finally {
        await db.close();
      }
    });
  });
}
