import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/logging/diagnostic_logger.dart';
import 'package:scale_s400_local/core/security/secure_credentials_store.dart';
import 'package:scale_s400_local/data/db/app_database.dart';
import 'package:scale_s400_local/data/repositories/measurement_repository.dart';
import 'package:scale_s400_local/domain/models/measurement.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';
import 'package:scale_s400_local/domain/sync/lan_sync_crypto.dart';
import 'package:scale_s400_local/sync/lan_wifi/lan_sync_client.dart';
import 'package:scale_s400_local/sync/lan_wifi/lan_sync_server.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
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

  test('reconciles different default profile UUIDs between PC and Android and preserves all measurements', () async {
    final winDb = AppDatabase.forTesting(NativeDatabase.memory());
    final androidDb = AppDatabase.forTesting(NativeDatabase.memory());
    final winRepo = MeasurementRepository(winDb);
    final androidRepo = MeasurementRepository(androidDb);
    final winStore = InMemoryCredentialsStore(deviceId: 'win-pc-002');
    final androidStore = InMemoryCredentialsStore(deviceId: 'android-002');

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
      // PC tiene el perfil por defecto con UUID A
      final winProfile = UserProfile(
        uuid: 'win-default-uuid',
        name: 'Usuario Principal',
        sex: Sex.male,
        birthDate: DateTime.utc(1992, 6, 15),
        heightCm: 178,
        updatedAtUtc: DateTime.utc(2026, 12, 20, 7, 0),
      );
      await winRepo.upsertProfile(winProfile);
      await winRepo.upsertMeasurement(
        Measurement(
          uuid: 'win-imported-1',
          userId: winProfile.uuid,
          measuredAtUtc: DateTime.utc(2026, 12, 18, 8, 0),
          updatedAtUtc: DateTime.utc(2026, 12, 18, 8, 0),
          sourceDeviceId: 'win-pc-002',
          captureSource: CaptureSource.imported,
          evaluationSource: EvaluationSource.imported,
          weightKg: 77.5,
        ),
      );

      // Android tiene perfil personalizado con UUID B
      final androidProfile = UserProfile(
        uuid: 'android-custom-uuid',
        name: 'Fabi',
        sex: Sex.male,
        birthDate: DateTime.utc(1995, 3, 10),
        heightCm: 182,
        targetWeightKg: 74.0,
        updatedAtUtc: DateTime.utc(2026, 12, 21, 1, 50),
      );
      await androidRepo.upsertProfile(androidProfile);
      await androidRepo.upsertMeasurement(
        Measurement(
          uuid: 'android-live-1',
          userId: androidProfile.uuid,
          measuredAtUtc: DateTime.utc(2026, 12, 21, 1, 52),
          updatedAtUtc: DateTime.utc(2026, 12, 21, 1, 52),
          sourceDeviceId: 'android-002',
          captureSource: CaptureSource.bleGattLive,
          evaluationSource: EvaluationSource.formulaFallback,
          weightKg: 75.8,
        ),
      );

      await server.start(
        bindAddress: InternetAddress.loopbackIPv4,
        port: 0,
        enableUdpDiscovery: false,
      );
      final pairing = await server.buildPairingPayload(
        overrideHost: '127.0.0.1',
      );
      final peer = await client.pairFromPayload(pairing);

      await client.syncWithPeer(peer);

      // El PC debe mostrar ahora el perfil 'Fabi' (182 cm) y ambas mediciones
      final winPrimary = await winRepo.watchPrimaryProfile().first;
      expect(winPrimary, isNotNull);
      expect(winPrimary!.name, 'Fabi');
      expect(winPrimary.heightCm, 182);

      final winMeas = await winRepo
          .watchActiveMeasurements(winPrimary.uuid)
          .first;
      expect(winMeas.map((m) => m.uuid).toSet(), {
        'win-imported-1',
        'android-live-1',
      });
    } finally {
      await server.stop();
      await winDb.close();
      await androidDb.close();
    }
  });

  test('A-02: propagates deleted tags without resurrection, stores server cursor (-5m), handles short deviceId and preserves pairedAtUtc', () async {
    final winDb = AppDatabase.forTesting(NativeDatabase.memory());
    final androidDb = AppDatabase.forTesting(NativeDatabase.memory());
    final winRepo = MeasurementRepository(winDb);
    final androidRepo = MeasurementRepository(androidDb);
    final winStore = InMemoryCredentialsStore(deviceId: 'pc');
    final androidStore = InMemoryCredentialsStore(deviceId: 'a1');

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
        uuid: 'profile-tags',
        name: 'Fabi',
        sex: Sex.male,
        birthDate: DateTime.utc(1992, 6, 15),
        heightCm: 178,
        updatedAtUtc: DateTime.utc(2026, 12, 20, 7, 0),
      );
      await winRepo.upsertProfile(profile);
      await androidRepo.upsertProfile(profile);

      final t0 = DateTime.utc(2026, 12, 20, 8, 0);
      await winRepo.upsertMeasurement(
        Measurement(
          uuid: 'm-tags',
          userId: profile.uuid,
          measuredAtUtc: t0,
          updatedAtUtc: t0,
          sourceDeviceId: 'pc',
          captureSource: CaptureSource.manual,
          evaluationSource: EvaluationSource.manual,
          weightKg: 76.0,
          tags: const ['Ayunas', 'Post-entreno'],
        ),
      );
      // En Android se eliminó el tag 'Post-entreno' con updatedAt más reciente
      await androidRepo.upsertMeasurement(
        Measurement(
          uuid: 'm-tags',
          userId: profile.uuid,
          measuredAtUtc: t0,
          updatedAtUtc: t0.add(const Duration(minutes: 2)),
          sourceDeviceId: 'a1',
          captureSource: CaptureSource.manual,
          evaluationSource: EvaluationSource.manual,
          weightKg: 76.0,
          tags: const ['Ayunas'],
        ),
      );

      await server.start(
        bindAddress: InternetAddress.loopbackIPv4,
        port: 0,
        enableUdpDiscovery: false,
      );
      final pairing = await server.buildPairingPayload(
        overrideHost: '127.0.0.1',
      );
      final peer = await client.pairFromPayload(pairing);

      final res1 = await client.syncWithPeer(peer);
      final winMeas = await winRepo.watchActiveMeasurements(profile.uuid).first;
      expect(winMeas.single.tags, ['Ayunas']);

      // Verificar que el servidor guardó peer con deviceId corto 'a1' sin RangeError
      final serverPeers1 = await winRepo.watchSyncPeers().first;
      expect(serverPeers1.length, 1);
      final firstPairedAt = serverPeers1.first.pairedAtUtc;

      // Verificar cursor devuelto por el servidor con margen de -5 minutos
      final clientPeers = await androidRepo.watchSyncPeers().first;
      final storedCursor = clientPeers.single.lastSyncCursorUtc;
      expect(storedCursor, isNotNull);
      final diff = res1.completedAtUtc.difference(storedCursor!).inMinutes;
      expect(diff, inInclusiveRange(4, 6));

      // Segundo sync: pairedAtUtc en servidor debe preservarse intacto
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await client.syncWithPeer(clientPeers.single);
      final serverPeers2 = await winRepo.watchSyncPeers().first;
      expect(serverPeers2.single.pairedAtUtc, firstPairedAt);
    } finally {
      await server.stop();
      await winDb.close();
      await androidDb.close();
    }
  });

  test('A-07: LanSyncServer rejects malformed Base64/nonce with 400, bad key with 401 and oversize body with 413', () async {
    final winDb = AppDatabase.forTesting(NativeDatabase.memory());
    final winRepo = MeasurementRepository(winDb);
    final winStore = InMemoryCredentialsStore(deviceId: 'win-sec');

    final server = LanSyncServer(
      repository: winRepo,
      credentialsStore: winStore,
      logger: DiagnosticLogger(winRepo),
      maxBodyBytes: 1024, // 1 KB para test rápido de HTTP 413
    );

    final httpClient = HttpClient();
    try {
      await server.start(
        bindAddress: InternetAddress.loopbackIPv4,
        port: 0,
        enableUdpDiscovery: false,
      );
      final syncUri = Uri.parse('http://127.0.0.1:${server.boundPort}/sync');
      final nowTs = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

      Future<int> postRaw(String body) async {
        final req = await httpClient.postUrl(syncUri);
        req.persistentConnection = false;
        req.headers.contentType = ContentType.json;
        req.write(body);
        final resp = await req.close();
        await resp.drain<void>();
        return resp.statusCode;
      }

      // 1. Base64 corrupto -> 400 (no 500)
      final codeBadB64 = await postRaw(
        jsonEncode({
          'v': 1,
          'device_id': 'attacker',
          'ts': nowTs,
          'nonce': '!!!not-base64!!!',
          'ct': '!!!not-base64!!!',
        }),
      );
      expect(codeBadB64, HttpStatus.badRequest);

      // 2. Nonce con longitud != 12 bytes -> 400 (no 500)
      final codeBadNonce = await postRaw(
        jsonEncode({
          'v': 1,
          'device_id': 'attacker',
          'ts': nowTs,
          'nonce': base64Encode([1, 2, 3, 4]),
          'ct': base64Encode(List.filled(32, 0)),
        }),
      );
      expect(codeBadNonce, HttpStatus.badRequest);

      // 3. Sobre válido cifrado con clave incorrecta -> 401
      final wrongKey = LanSyncCrypto.generateRandomSecretB64();
      final wrongEnv = LanSyncCrypto().encryptEnvelope(
        deviceId: 'attacker',
        secretKeyB64: wrongKey,
        payloadJson: {'test': true},
      );
      final codeBadKey = await postRaw(jsonEncode(wrongEnv));
      expect(codeBadKey, HttpStatus.unauthorized);

      // 4. Payload por encima de maxBodyBytes -> 413
      final bigBody = jsonEncode({'pad': 'A' * 2048});
      final codeTooLarge = await postRaw(bigBody);
      expect(codeTooLarge, HttpStatus.requestEntityTooLarge);
    } finally {
      httpClient.close(force: true);
      await server.stop();
      await winDb.close();
    }
  });
}
