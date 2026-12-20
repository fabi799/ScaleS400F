import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/logging/diagnostic_logger.dart';
import 'package:scale_s400_local/core/security/secure_credentials_store.dart';
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';
import 'package:scale_s400_local/sync/lan_wifi/lan_sync_client.dart';
import 'package:scale_s400_local/sync/lan_wifi/lan_sync_server.dart';

void main() {
  test(
    'end-to-end LAN Sync loopback merges Android and Windows DBs over AEAD',
    () async {
      final winDb = AppDatabase.forTesting(NativeDatabase.memory());
      final androidDb = AppDatabase.forTesting(NativeDatabase.memory());
      final winRepo = MeasurementRepository(winDb);
      final androidRepo = MeasurementRepository(androidDb);
      final winStore = InMemoryCredentialsStore(deviceId: 'win-pc-001');
      final androidStore = InMemoryCredentialsStore(deviceId: 'android-001');

      final server = LanSyncServer(
        repository: winRepo,
        credentialsStore: winStore,
        logger: DiagnosticLogger(winRepo),
      );
      final client = LanSyncClient(
        repository: androidRepo,
        credentialsStore: androidStore,
        logger: DiagnosticLogger(androidRepo),
      );

      try {
        final profile = UserProfile(
          uuid: 'profile-shared',
          name: 'Fabi',
          sex: Sex.male,
          birthDate: DateTime.utc(1992, 6, 15),
          heightCm: 178,
          updatedAtUtc: DateTime.utc(2026, 12, 20, 7, 0),
        );
        await winRepo.upsertProfile(profile);
        await androidRepo.upsertProfile(profile);

        // Medición exclusiva en Windows (ej. importada)
        await winRepo.upsertMeasurement(
          Measurement(
            uuid: 'win-only-1',
            userId: profile.uuid,
            measuredAtUtc: DateTime.utc(2026, 12, 19, 8, 0),
            updatedAtUtc: DateTime.utc(2026, 12, 19, 8, 0),
            sourceDeviceId: 'win-pc-001',
            captureSource: CaptureSource.imported,
            evaluationSource: EvaluationSource.imported,
            weightKg: 77.1,
          ),
        );

        // Medición exclusiva en Android (ej. capturada por BLE S400)
        await androidRepo.upsertMeasurement(
          Measurement(
            uuid: 'android-ble-1',
            userId: profile.uuid,
            measuredAtUtc: DateTime.utc(2026, 12, 20, 8, 0),
            updatedAtUtc: DateTime.utc(2026, 12, 20, 8, 0),
            sourceDeviceId: 'android-001',
            captureSource: CaptureSource.bleGattOffline,
            evaluationSource: EvaluationSource.scaleNative,
            weightKg: 76.4,
            impedance50khzOhm: 485.0,
            impedance250khzOhm: 430.5,
            bodyScore: 86,
          ),
        );

        // Arrancar servidor real en 127.0.0.1 puerto efímero (sin UDP en test)
        await server.start(
          bindAddress: InternetAddress.loopbackIPv4,
          port: 0,
          enableUdpDiscovery: false,
        );

        final pairing = await server.buildPairingPayload(
          overrideHost: '127.0.0.1',
        );
        final peer = await client.pairFromPayload(pairing);

        final result = await client.syncWithPeer(peer);
        expect(result.pushedMeasurements, 1);
        expect(result.pulledMeasurements, 2);

        // Ambos dispositivos deben quedar idénticos con las 2 mediciones
        final winAll = await winRepo
            .watchActiveMeasurements(profile.uuid)
            .first;
        final androidAll = await androidRepo
            .watchActiveMeasurements(profile.uuid)
            .first;
        expect(winAll.map((m) => m.uuid).toSet(), {
          'win-only-1',
          'android-ble-1',
        });
        expect(androidAll.map((m) => m.uuid).toSet(), {
          'win-only-1',
          'android-ble-1',
        });
      } finally {
        await server.stop();
        await winDb.close();
        await androidDb.close();
      }
    },
  );
}
