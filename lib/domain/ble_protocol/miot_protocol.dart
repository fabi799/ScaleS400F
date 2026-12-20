import 'dart:convert';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../body_composition/body_composition_calculator.dart';
import '../models/measurement.dart';
import '../models/metric_definition.dart';
import '../models/user_profile.dart';
import 's400_constants.dart';

class MiotArg {
  const MiotArg({required this.piid, required this.type, required this.value});

  final int piid;
  final int type;
  final Object value;
}

class MiotMessage {
  const MiotMessage({
    required this.op,
    required this.tid,
    this.siid,
    this.iid,
    this.code,
    this.values = const {},
  });

  final int op;
  final int tid;
  final int? siid;
  final int? iid;
  final int? code;
  final Map<int, Object> values;
}

/// Codificador y parser de mensajes MIoT-over-BLE y registros offline de
/// 33 campos de la Xiaomi S400 (`fw 2.1.1_0006`).
class MiotProtocol {
  const MiotProtocol._();

  static Uint8List _encodeValue(int type, Object value) {
    Uint8List raw;
    if (type == S400Constants.miotTypeUint8) {
      raw = Uint8List.fromList([(value as int) & 0xFF]);
    } else if (type == S400Constants.miotTypeUint32) {
      raw = Uint8List(4);
      ByteData.sublistView(raw).setUint32(0, value as int, Endian.little);
    } else if (type == S400Constants.miotTypeString) {
      raw = Uint8List.fromList(utf8.encode(value as String));
    } else {
      raw = Uint8List.fromList(value as List<int>);
    }

    final tl = (type << 12) | (raw.length & 0x0FFF);
    final header = Uint8List(2);
    ByteData.sublistView(header).setUint16(0, tl, Endian.little);
    return concatBytes([header, raw]);
  }

  static Object _decodeValue(int type, Uint8List raw) {
    if (type == S400Constants.miotTypeString) {
      return ascii.decode(raw, allowInvalid: true).replaceAll('\x00', '');
    }
    if (type == S400Constants.miotTypeUint8 ||
        type == S400Constants.miotTypeUint32 ||
        raw.length == 1 ||
        raw.length == 2 ||
        raw.length == 4) {
      var val = 0;
      for (var i = raw.length - 1; i >= 0; i--) {
        val = (val << 8) | raw[i];
      }
      return val;
    }
    return raw;
  }

  static Uint8List buildAction({
    required int tid,
    required int siid,
    required int aiid,
    required List<MiotArg> args,
  }) {
    final bodyParts = <Uint8List>[
      Uint8List.fromList([
        S400Constants.miotOpAction,
        siid & 0xFF,
        aiid & 0xFF,
        (aiid >> 8) & 0xFF,
        args.length & 0xFF,
      ]),
    ];

    for (final arg in args) {
      final piidBytes = Uint8List(2);
      ByteData.sublistView(piidBytes).setUint16(0, arg.piid, Endian.little);
      bodyParts.add(piidBytes);
      bodyParts.add(_encodeValue(arg.type, arg.value));
    }

    final body = concatBytes(bodyParts);
    final total = 4 + body.length;
    final header = Uint8List(4);
    final hbd = ByteData.sublistView(header);
    hbd.setUint16(0, (0x2 << 12) | (total & 0x0FFF), Endian.little);
    hbd.setUint16(2, tid & 0xFFFF, Endian.little);
    return concatBytes([header, body]);
  }

  /// Construye `request-offline-data` (`siid=9, aiid=1, piid=4, uint8=0`).
  /// Nunca envía `end-of-reception` (`siid=9, aiid=2`, ADR-003).
  static Uint8List buildRequestOfflineData(int tid) {
    return buildAction(
      tid: tid,
      siid: S400Constants.siidOffline,
      aiid: S400Constants.aiidRequestOffline,
      args: const [
        MiotArg(
          piid: S400Constants.piidOnlyUploadCount,
          type: S400Constants.miotTypeUint8,
          value: 0,
        ),
      ],
    );
  }

  static MiotMessage? parseMessage(Uint8List data) {
    if (data.length < 5 || (data[1] >> 4) != 0x2) return null;
    final bd = ByteData.sublistView(data);
    final tid = bd.getUint16(2, Endian.little);
    final op = bd.getUint8(4);

    if (op == S400Constants.miotOpActionReply) {
      if (data.length < 7) return null;
      final code = bd.getInt16(5, Endian.little);
      return MiotMessage(op: op, tid: tid, code: code);
    }

    if (op == S400Constants.miotOpEvent) {
      if (data.length < 9) return null;
      final siid = bd.getUint8(5);
      final iid = bd.getUint16(6, Endian.little);
      final argc = bd.getUint8(8);
      var pos = 9;
      final values = <int, Object>{};
      for (var i = 0; i < argc; i++) {
        if (pos + 4 > data.length) return null;
        final piid = bd.getUint16(pos, Endian.little);
        final tl = bd.getUint16(pos + 2, Endian.little);
        pos += 4;
        final len = tl & 0x0FFF;
        if (pos + len > data.length) return null;
        values[piid] = _decodeValue(tl >> 12, data.sublist(pos, pos + len));
        pos += len;
      }
      return MiotMessage(
        op: op,
        tid: tid,
        siid: siid,
        iid: iid,
        values: values,
      );
    }

    return MiotMessage(op: op, tid: tid);
  }
}

/// Registro individual almacenado y evaluado internamente por la S400 (33 campos).
class S400StoredRecord {
  const S400StoredRecord({
    required this.index,
    required this.profileSlot,
    required this.weightKg,
    required this.deviceTimestamp,
    this.heartRateBpm,
    this.impedance50khzOhm,
    this.impedance250khzOhm,
    this.bmi,
    this.fatPercent,
    this.fatMassKg,
    this.muscleMassKg,
    this.musclePercent,
    this.fatFreeMassKg,
    this.waterPercent,
    this.waterMassKg,
    this.boneMassKg,
    this.bonePercent,
    this.visceralFat,
    this.proteinPercent,
    this.proteinMassKg,
    this.bmrKcalDay,
    this.idealWeightKg,
    this.metabolicAgeYears,
    this.bodyTypeCode,
    this.bodyTypeName,
    this.bodyScore,
    required this.hasNativeBodyComp,
    required this.rawCsv,
  });

  final int index;
  final int profileSlot;
  final double weightKg;
  final int deviceTimestamp;
  final int? heartRateBpm;
  final double? impedance50khzOhm;
  final double? impedance250khzOhm;

  final double? bmi;
  final double? fatPercent;
  final double? fatMassKg;
  final double? muscleMassKg;
  final double? musclePercent;
  final double? fatFreeMassKg;
  final double? waterPercent;
  final double? waterMassKg;
  final double? boneMassKg;
  final double? bonePercent;
  final double? visceralFat;
  final double? proteinPercent;
  final double? proteinMassKg;
  final int? bmrKcalDay;
  final double? idealWeightKg;
  final int? metabolicAgeYears;
  final int? bodyTypeCode;
  final String? bodyTypeName;
  final int? bodyScore;

  final bool hasNativeBodyComp;
  final String rawCsv;

  static double _div10(int v) => (v / 10.0 * 10).roundToDouble() / 10.0;

  static S400StoredRecord? parseRecord(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(',');
    if (parts.length < 33) return null;

    final f = <int>[];
    for (final p in parts) {
      final parsed = int.tryParse(p.trim());
      if (parsed == null) return null;
      f.add(parsed);
    }

    if (f[4] <= 0) return null;

    final profileSlot = f[2];
    final imp50 = f[31] > 0 ? _div10(f[31]) : null;
    final imp250 = f[32] > 0 ? _div10(f[32]) : null;
    final hr = (f[5] >= 30 && f[5] <= 230) ? f[5] : null;

    final hasUser = profileSlot > 0;
    final hasImpedance = imp50 != null || imp250 != null;
    final hasNativeBody = hasUser && hasImpedance;

    final bodyTypeCode =
        hasNativeBody && s400BodyTypeLabelsEs.containsKey(f[22]) ? f[22] : null;
    final bodyTypeName = bodyTypeCode != null
        ? s400BodyTypeLabelsEs[bodyTypeCode]
        : null;

    return S400StoredRecord(
      index: f[0],
      profileSlot: profileSlot,
      weightKg: _div10(f[4]),
      deviceTimestamp: f[7],
      heartRateBpm: hr,
      impedance50khzOhm: imp50,
      impedance250khzOhm: imp250,
      bmi: (hasUser && f[15] > 0) ? _div10(f[15]) : null,
      fatPercent: hasNativeBody ? _div10(f[8]) : null,
      muscleMassKg: hasNativeBody ? _div10(f[9]) : null,
      waterPercent: hasNativeBody ? _div10(f[10]) : null,
      boneMassKg: hasNativeBody ? _div10(f[11]) : null,
      visceralFat: hasNativeBody ? f[12].toDouble() : null,
      proteinPercent: hasNativeBody ? _div10(f[13]) : null,
      idealWeightKg: hasNativeBody ? _div10(f[16]) : null,
      bmrKcalDay: hasNativeBody ? f[21] : null,
      metabolicAgeYears: hasNativeBody ? f[23] : null,
      bodyScore: hasNativeBody ? f[24] : null,
      musclePercent: hasNativeBody ? _div10(f[25]) : null,
      bonePercent: hasNativeBody ? _div10(f[26]) : null,
      fatMassKg: hasNativeBody ? _div10(f[27]) : null,
      fatFreeMassKg: hasNativeBody ? _div10(f[28]) : null,
      waterMassKg: hasNativeBody ? _div10(f[29]) : null,
      proteinMassKg: hasNativeBody ? _div10(f[30]) : null,
      bodyTypeCode: bodyTypeCode,
      bodyTypeName: bodyTypeName,
      hasNativeBodyComp: hasNativeBody,
      rawCsv: trimmed,
    );
  }

  static List<S400StoredRecord> parseRecords(String underscoreSeparated) {
    final result = <S400StoredRecord>[];
    for (final part in underscoreSeparated.split('_')) {
      final rec = parseRecord(part);
      if (rec != null) result.add(rec);
    }
    return result;
  }

  Measurement toMeasurement({
    required UserProfile profile,
    required BodyCompositionCalculator fallbackCalculator,
    required String sourceDeviceId,
    List<String> tags = const [],
  }) {
    final now = DateTime.now().toUtc();
    final measuredAt = deviceTimestamp > 1600000000
        ? DateTime.fromMillisecondsSinceEpoch(
            deviceTimestamp * 1000,
            isUtc: true,
          )
        : now;

    final ratio =
        (impedance50khzOhm != null &&
            impedance50khzOhm! > 0 &&
            impedance250khzOhm != null)
        ? double.parse(
            (impedance250khzOhm! / impedance50khzOhm!).toStringAsFixed(3),
          )
        : null;

    if (hasNativeBodyComp) {
      return Measurement(
        uuid: const Uuid().v4(),
        userId: profile.uuid,
        measuredAtUtc: measuredAt,
        updatedAtUtc: now,
        sourceDeviceId: sourceDeviceId,
        captureSource: CaptureSource.bleGattOffline,
        evaluationSource: EvaluationSource.scaleNative,
        weightKg: weightKg,
        bmi: bmi,
        fatPercent: fatPercent,
        fatMassKg: fatMassKg,
        muscleMassKg: muscleMassKg,
        musclePercent: musclePercent,
        fatFreeMassKg: fatFreeMassKg,
        waterPercent: waterPercent,
        waterMassKg: waterMassKg,
        boneMassKg: boneMassKg,
        bonePercent: bonePercent,
        visceralFat: visceralFat,
        proteinPercent: proteinPercent,
        proteinMassKg: proteinMassKg,
        bmrKcalDay: bmrKcalDay,
        idealWeightKg: idealWeightKg,
        heartRateBpm: heartRateBpm,
        metabolicAgeYears: metabolicAgeYears,
        bodyTypeCode: bodyTypeCode,
        bodyTypeName: bodyTypeName,
        bodyScore: bodyScore,
        impedance50khzOhm: impedance50khzOhm,
        impedance250khzOhm: impedance250khzOhm,
        impedanceRatio: ratio,
        tags: tags,
        deviceTimestamp: deviceTimestamp,
        rawPayload: rawCsv,
      );
    }

    // Fallback cuando no hubo reconocimiento de perfil en báscula (f[2]==0)
    final imp = impedance50khzOhm ?? impedance250khzOhm;
    final comp = imp != null
        ? fallbackCalculator.compute(
            weightKg: weightKg,
            impedance50khzOhm: imp,
            profile: profile,
            at: measuredAt,
          )
        : null;

    return Measurement(
      uuid: const Uuid().v4(),
      userId: profile.uuid,
      measuredAtUtc: measuredAt,
      updatedAtUtc: now,
      sourceDeviceId: sourceDeviceId,
      captureSource: CaptureSource.bleGattOffline,
      evaluationSource: EvaluationSource.formulaFallback,
      weightKg: weightKg,
      bmi: bmi ?? comp?.bmi,
      fatPercent: comp?.fatPercent,
      fatMassKg: comp?.fatMassKg,
      muscleMassKg: comp?.muscleMassKg,
      musclePercent: comp?.musclePercent,
      fatFreeMassKg: comp?.fatFreeMassKg,
      waterPercent: comp?.waterPercent,
      waterMassKg: comp?.waterMassKg,
      boneMassKg: comp?.boneMassKg,
      bonePercent: comp?.bonePercent,
      visceralFat: comp?.visceralFat,
      proteinPercent: comp?.proteinPercent,
      proteinMassKg: comp?.proteinMassKg,
      bmrKcalDay: comp?.bmrKcalDay,
      idealWeightKg: comp?.idealWeightKg,
      heartRateBpm: heartRateBpm,
      metabolicAgeYears: comp?.metabolicAgeYears,
      bodyTypeCode: comp?.bodyTypeCode,
      bodyTypeName: comp?.bodyTypeName,
      bodyScore: comp?.bodyScore,
      impedance50khzOhm: impedance50khzOhm,
      impedance250khzOhm: impedance250khzOhm,
      impedanceRatio: ratio,
      tags: tags,
      deviceTimestamp: deviceTimestamp,
      rawPayload: rawCsv,
    );
  }
}
