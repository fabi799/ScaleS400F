import 'dart:convert';

import '../models/body_tape_measurement.dart';
import '../models/measurement.dart';
import '../models/user_profile.dart';

/// Paquete versionado `sync_bundle.json` intercambiado por `SyncProvider`.
class SyncBundle {
  const SyncBundle({
    this.schemaVersion = 1,
    required this.deviceId,
    required this.generatedAtUtc,
    this.cursorSinceUtc,
    this.serverCursorUtc,
    required this.profiles,
    required this.measurements,
    this.bodyTapeMeasurements = const [],
  });

  final int schemaVersion;
  final String deviceId;
  final DateTime generatedAtUtc;
  final DateTime? cursorSinceUtc;
  final DateTime? serverCursorUtc;
  final List<UserProfile> profiles;
  final List<Measurement> measurements;
  final List<BodyTapeMeasurement> bodyTapeMeasurements;

  Map<String, dynamic> toJson() => {
    'schema_version': schemaVersion,
    'device_id': deviceId,
    'generated_at_utc': generatedAtUtc.toUtc().toIso8601String(),
    'cursor_since_utc': cursorSinceUtc?.toUtc().toIso8601String(),
    'server_cursor_utc': serverCursorUtc?.toUtc().toIso8601String(),
    'profiles': profiles.map(_profileToJson).toList(),
    'measurements': measurements.map(_measurementToJson).toList(),
    'body_tape_measurements': bodyTapeMeasurements
        .map((e) => e.toJson())
        .toList(),
  };

  factory SyncBundle.fromJson(Map<String, dynamic> json) {
    final profilesList = (json['profiles'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_profileFromJson)
        .toList();
    final measurementsList =
        (json['measurements'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(_measurementFromJson)
            .toList();
    final bodyTapeList =
        (json['body_tape_measurements'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(BodyTapeMeasurement.fromJson)
            .toList();

    return SyncBundle(
      schemaVersion: (json['schema_version'] as num?)?.toInt() ?? 1,
      deviceId: json['device_id']?.toString() ?? 'unknown',
      generatedAtUtc: DateTime.parse(json['generated_at_utc'] as String)
          .toUtc(),
      cursorSinceUtc: json['cursor_since_utc'] != null
          ? DateTime.parse(json['cursor_since_utc'] as String).toUtc()
          : null,
      serverCursorUtc: json['server_cursor_utc'] != null
          ? DateTime.parse(json['server_cursor_utc'] as String).toUtc()
          : null,
      profiles: profilesList,
      measurements: measurementsList,
      bodyTapeMeasurements: bodyTapeList,
    );
  }

  static Map<String, dynamic> _profileToJson(UserProfile p) => {
    'uuid': p.uuid,
    'name': p.name,
    'sex': p.sex.name,
    'birth_date': p.birthDate.toUtc().toIso8601String(),
    'height_cm': p.heightCm,
    'scale_profile_slot': p.scaleProfileSlot,
    'target_weight_kg': p.targetWeightKg,
    'target_fat_percent': p.targetFatPercent,
    'is_guest': p.isGuest,
    'updated_at_utc': p.updatedAtUtc.toUtc().toIso8601String(),
    'deleted_at_utc': p.deletedAtUtc?.toUtc().toIso8601String(),
  };

  static UserProfile _profileFromJson(Map<String, dynamic> m) => UserProfile(
    uuid: m['uuid'] as String,
    name: m['name'] as String,
    sex: Sex.fromWire(m['sex'] as String? ?? 'male'),
    birthDate: DateTime.parse(m['birth_date'] as String).toUtc(),
    heightCm: (m['height_cm'] as num).toInt(),
    scaleProfileSlot: (m['scale_profile_slot'] as num?)?.toInt(),
    targetWeightKg: (m['target_weight_kg'] as num?)?.toDouble(),
    targetFatPercent: (m['target_fat_percent'] as num?)?.toDouble(),
    isGuest: m['is_guest'] as bool? ?? false,
    updatedAtUtc: DateTime.parse(m['updated_at_utc'] as String).toUtc(),
    deletedAtUtc: m['deleted_at_utc'] != null
        ? DateTime.parse(m['deleted_at_utc'] as String).toUtc()
        : null,
  );

  static Map<String, dynamic> _measurementToJson(Measurement m) => {
    'uuid': m.uuid,
    'user_id': m.userId,
    'measured_at_utc': m.measuredAtUtc.toUtc().toIso8601String(),
    'updated_at_utc': m.updatedAtUtc.toUtc().toIso8601String(),
    'deleted_at_utc': m.deletedAtUtc?.toUtc().toIso8601String(),
    'source_device_id': m.sourceDeviceId,
    'capture_source': m.captureSource.wire,
    'evaluation_source': m.evaluationSource.wire,
    'weight_kg': m.weightKg,
    'bmi': m.bmi,
    'fat_percent': m.fatPercent,
    'fat_mass_kg': m.fatMassKg,
    'muscle_mass_kg': m.muscleMassKg,
    'muscle_percent': m.musclePercent,
    'fat_free_mass_kg': m.fatFreeMassKg,
    'water_percent': m.waterPercent,
    'water_mass_kg': m.waterMassKg,
    'bone_mass_kg': m.boneMassKg,
    'bone_percent': m.bonePercent,
    'visceral_fat': m.visceralFat,
    'protein_percent': m.proteinPercent,
    'protein_mass_kg': m.proteinMassKg,
    'bmr_kcal_day': m.bmrKcalDay,
    'ideal_weight_kg': m.idealWeightKg,
    'heart_rate_bpm': m.heartRateBpm,
    'metabolic_age_years': m.metabolicAgeYears,
    'body_type_code': m.bodyTypeCode,
    'body_type_name': m.bodyTypeName,
    'body_score': m.bodyScore,
    'impedance_50khz_ohm': m.impedance50khzOhm,
    'impedance_250khz_ohm': m.impedance250khzOhm,
    'impedance_ratio': m.computedImpedanceRatio,
    'is_outlier': m.isOutlier,
    'note': m.note,
    'tags': m.tags,
    'frame_counter': m.frameCounter,
    'device_timestamp': m.deviceTimestamp,
    'raw_payload': m.rawPayload,
  };

  static Measurement _measurementFromJson(Map<String, dynamic> m) =>
      Measurement(
        uuid: m['uuid'] as String,
        userId: m['user_id'] as String,
        measuredAtUtc: DateTime.parse(m['measured_at_utc'] as String).toUtc(),
        updatedAtUtc: DateTime.parse(m['updated_at_utc'] as String).toUtc(),
        deletedAtUtc: m['deleted_at_utc'] != null
            ? DateTime.parse(m['deleted_at_utc'] as String).toUtc()
            : null,
        sourceDeviceId: m['source_device_id'] as String? ?? 'remote',
        captureSource: CaptureSource.fromWire(
          m['capture_source'] as String? ?? '',
        ),
        evaluationSource: EvaluationSource.fromWire(
          m['evaluation_source'] as String? ?? '',
        ),
        weightKg: (m['weight_kg'] as num).toDouble(),
        bmi: (m['bmi'] as num?)?.toDouble(),
        fatPercent: (m['fat_percent'] as num?)?.toDouble(),
        fatMassKg: (m['fat_mass_kg'] as num?)?.toDouble(),
        muscleMassKg: (m['muscle_mass_kg'] as num?)?.toDouble(),
        musclePercent: (m['muscle_percent'] as num?)?.toDouble(),
        fatFreeMassKg: (m['fat_free_mass_kg'] as num?)?.toDouble(),
        waterPercent: (m['water_percent'] as num?)?.toDouble(),
        waterMassKg: (m['water_mass_kg'] as num?)?.toDouble(),
        boneMassKg: (m['bone_mass_kg'] as num?)?.toDouble(),
        bonePercent: (m['bone_percent'] as num?)?.toDouble(),
        visceralFat: (m['visceral_fat'] as num?)?.toDouble(),
        proteinPercent: (m['protein_percent'] as num?)?.toDouble(),
        proteinMassKg: (m['protein_mass_kg'] as num?)?.toDouble(),
        bmrKcalDay: (m['bmr_kcal_day'] as num?)?.toInt(),
        idealWeightKg: (m['ideal_weight_kg'] as num?)?.toDouble(),
        heartRateBpm: (m['heart_rate_bpm'] as num?)?.toInt(),
        metabolicAgeYears: (m['metabolic_age_years'] as num?)?.toInt(),
        bodyTypeCode: (m['body_type_code'] as num?)?.toInt(),
        bodyTypeName: m['body_type_name'] as String?,
        bodyScore: (m['body_score'] as num?)?.toInt(),
        impedance50khzOhm: (m['impedance_50khz_ohm'] as num?)?.toDouble(),
        impedance250khzOhm: (m['impedance_250khz_ohm'] as num?)?.toDouble(),
        impedanceRatio: (m['impedance_ratio'] as num?)?.toDouble(),
        isOutlier: m['is_outlier'] as bool? ?? false,
        note: m['note'] as String?,
        tags: (m['tags'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        frameCounter: (m['frame_counter'] as num?)?.toInt(),
        deviceTimestamp: (m['device_timestamp'] as num?)?.toInt(),
        rawPayload: m['raw_payload'] as String?,
      );
}

/// Payload contenido en el código QR de emparejamiento LAN Sync Wi-Fi "Plus".
class LanPairingPayload {
  const LanPairingPayload({
    this.version = 1,
    required this.peerDeviceId,
    required this.displayName,
    required this.host,
    this.port = 41401,
    required this.secretKeyB64,
  });

  final int version;
  final String peerDeviceId;
  final String displayName;
  final String host;
  final int port;
  final String secretKeyB64;

  String toPairingUri() {
    final jsonStr = jsonEncode({
      'v': version,
      'id': peerDeviceId,
      'name': displayName,
      'host': host,
      'port': port,
      'key': secretKeyB64,
    });
    final encoded = base64Url.encode(utf8.encode(jsonStr));
    return 'scales400sync://pair?data=$encoded';
  }

  static LanPairingPayload? tryParseUri(String raw) {
    try {
      final trimmed = raw.trim();
      String dataParam;
      if (trimmed.startsWith('scales400sync://')) {
        final uri = Uri.parse(trimmed);
        dataParam = uri.queryParameters['data'] ?? '';
      } else {
        dataParam = trimmed;
      }
      if (dataParam.isEmpty) return null;
      final normalized = base64Url.normalize(dataParam);
      final map = jsonDecode(
        utf8.decode(base64Url.decode(normalized)),
      ) as Map<String, dynamic>;
      final id = map['id'] as String?;
      final host = map['host'] as String?;
      final key = map['key'] as String?;
      if (id == null || host == null || key == null) return null;
      return LanPairingPayload(
        version: (map['v'] as num?)?.toInt() ?? 1,
        peerDeviceId: id,
        displayName: map['name'] as String? ?? 'Windows PC',
        host: host,
        port: (map['port'] as num?)?.toInt() ?? 41401,
        secretKeyB64: key,
      );
    } catch (_) {
      return null;
    }
  }
}

class SyncPeerRecord {
  const SyncPeerRecord({
    required this.peerDeviceId,
    required this.displayName,
    this.lastKnownIp,
    this.port = 41401,
    this.lastSyncCursorUtc,
    required this.pairedAtUtc,
  });

  final String peerDeviceId;
  final String displayName;
  final String? lastKnownIp;
  final int port;
  final DateTime? lastSyncCursorUtc;
  final DateTime pairedAtUtc;
}

class LanPeerInfo {
  const LanPeerInfo({
    required this.peerDeviceId,
    required this.displayName,
    required this.host,
    required this.port,
    required this.discoveredVia,
  });

  final String peerDeviceId;
  final String displayName;
  final String host;
  final int port;
  final String discoveredVia;
}

class SyncResult {
  const SyncResult({
    required this.peerName,
    required this.pushedMeasurements,
    required this.pulledMeasurements,
    required this.mergedMeasurements,
    required this.completedAtUtc,
  });

  final String peerName;
  final int pushedMeasurements;
  final int pulledMeasurements;
  final int mergedMeasurements;
  final DateTime completedAtUtc;
}
