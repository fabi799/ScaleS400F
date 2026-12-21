import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'miot_protocol.dart';
import 's400_constants.dart';
import 's400_crypto.dart';

class S400AuthException implements Exception {
  S400AuthException(this.message);
  final String message;

  @override
  String toString() => 'S400AuthException: $message';
}

class S400BadTokenException extends S400AuthException {
  S400BadTokenException(super.message);
}

/// Ensamblador de parcelas multipaquete para CMTP (`0x1b`).
class CmtpParcelAssembler {
  int _expected = 0;
  final List<int> _buffer = [];
  int? lastParcelType;

  ({Uint8List? ackToWrite, Uint8List? completePayload}) feed(Uint8List data) {
    if (data.length >= 6 &&
        data[0] == 0 &&
        data[1] == 0 &&
        data[2] == 0 &&
        data[5] == 0) {
      lastParcelType = data[3];
      _expected = data[4];
      _buffer.clear();
      return (ackToWrite: S400Constants.rcvRdy, completePayload: null);
    }

    if (data.length >= 2 && data[1] == 0 && _expected > 0) {
      final frameNum = data[0];
      _buffer.addAll(data.sublist(2));
      if (frameNum >= _expected) {
        final full = Uint8List.fromList(_buffer);
        _expected = 0;
        _buffer.clear();
        return (ackToWrite: S400Constants.rcvOk, completePayload: full);
      }
    }

    return (ackToWrite: null, completePayload: null);
  }
}

/// Construye cabecera + tramas de 18 bytes para envío multipaquete.
({Uint8List header, List<Uint8List> frames}) buildOutboundParcelFrames(
  Uint8List payload, {
  int parcelType = 0x00,
  int chunkSize = 18,
}) {
  final frames = <Uint8List>[];
  for (var i = 0; i < payload.length; i += chunkSize) {
    final end = min(i + chunkSize, payload.length);
    final seq = (i ~/ chunkSize) + 1;
    final chunk = payload.sublist(i, end);
    frames.add(Uint8List.fromList([seq & 0xFF, (seq >> 8) & 0xFF, ...chunk]));
  }
  final header = Uint8List.fromList([
    0x00,
    0x00,
    0x00,
    parcelType & 0xFF,
    frames.length & 0xFF,
    (frames.length >> 8) & 0xFF,
  ]);
  return (header: header, frames: frames);
}

enum S400CmtpEventType {
  live,
  finalFrame,
  offlineRecords,
  offlineCount,
  actionReply,
  raw,
}

class S400CmtpEvent {
  const S400CmtpEvent({
    required this.type,
    this.weightKg,
    this.isStable = false,
    this.impedance50khzOhm,
    this.impedance250khzOhm,
    this.profileSlot,
    this.deviceTimestamp,
    this.fields = const [],
    this.miot,
    required this.plaintext,
  });

  final S400CmtpEventType type;
  final double? weightKg;
  final bool isStable;
  final double? impedance50khzOhm;
  final double? impedance250khzOhm;
  final int? profileSlot;
  final int? deviceTimestamp;
  final List<String> fields;
  final MiotMessage? miot;
  final Uint8List plaintext;
}

/// Parsea el texto claro descifrado desde `CMTP (0x1b)`.
S400CmtpEvent parseCmtpPlaintext(Uint8List plaintext) {
  final miot = MiotProtocol.parseMessage(plaintext);
  if (miot != null && miot.op == S400Constants.miotOpActionReply) {
    return S400CmtpEvent(
      type: S400CmtpEventType.actionReply,
      miot: miot,
      plaintext: plaintext,
    );
  }
  if (miot != null &&
      miot.op == S400Constants.miotOpEvent &&
      miot.siid == S400Constants.siidOffline) {
    final type = switch (miot.iid) {
      S400Constants.eiidOfflineRecords => S400CmtpEventType.offlineRecords,
      S400Constants.eiidOfflineCount => S400CmtpEventType.offlineCount,
      _ => S400CmtpEventType.raw,
    };
    return S400CmtpEvent(type: type, miot: miot, plaintext: plaintext);
  }

  final sepIdx = plaintext.indexOf(0xA0);
  if (sepIdx < 0 || sepIdx + 1 >= plaintext.length) {
    return S400CmtpEvent(type: S400CmtpEventType.raw, plaintext: plaintext);
  }

  final text = ascii
      .decode(plaintext.sublist(sepIdx + 1), allowInvalid: true)
      .replaceAll('\x00', '')
      .trim();
  final parts = text.split(',');

  int? parseInt(String s) => int.tryParse(s.trim());
  double? div10(int? v) => v == null ? null : v / 10.0;

  if (parts.length == 2) {
    return S400CmtpEvent(
      type: S400CmtpEventType.live,
      weightKg: div10(parseInt(parts[0])),
      isStable: parts[1].trim() == '1',
      fields: parts,
      plaintext: plaintext,
    );
  }

  if (parts.length >= 8) {
    final profile = parseInt(parts[1]);
    final imp50 = parseInt(parts[parts.length - 2]);
    final imp250 = parseInt(parts[parts.length - 1]);
    return S400CmtpEvent(
      type: S400CmtpEventType.finalFrame,
      profileSlot: (profile != null && profile > 0) ? profile : null,
      weightKg: div10(parseInt(parts[3])),
      isStable: parts[4].trim() == '1',
      deviceTimestamp: parseInt(parts[6]),
      impedance50khzOhm: (imp50 != null && imp50 > 0) ? imp50 / 10.0 : null,
      impedance250khzOhm: (imp250 != null && imp250 > 0) ? imp250 / 10.0 : null,
      fields: parts,
      plaintext: plaintext,
    );
  }

  return S400CmtpEvent(
    type: S400CmtpEventType.raw,
    fields: parts,
    plaintext: plaintext,
  );
}

/// Enlace GATT mínimo abstracto (implementado por `FlutterBluePlusGattLink`
/// en Android y por `FakeS400Scale` en tests unitarios en Dart puro).
abstract class S400GattLink {
  Future<void> writeCharacteristic(String charUuid, Uint8List data);
  Stream<Uint8List> notificationsFor(String charUuid);
}

class _AsyncQueue<T> {
  final Queue<T> _items = Queue<T>();
  final Queue<Completer<T>> _waiters = Queue<Completer<T>>();
  bool _closed = false;

  void add(T item) {
    if (_closed) return;
    if (_waiters.isNotEmpty) {
      _waiters.removeFirst().complete(item);
    } else {
      _items.add(item);
    }
  }

  Future<T> take(Duration timeout) {
    if (_items.isNotEmpty) {
      return Future.value(_items.removeFirst());
    }
    if (_closed) {
      return Future.error(
        S400AuthException('Sesión GATT cerrada o desconectada'),
      );
    }
    final completer = Completer<T>();
    _waiters.add(completer);
    return completer.future.timeout(
      timeout,
      onTimeout: () {
        _waiters.remove(completer);
        throw TimeoutException('Timed out waiting for GATT notification');
      },
    );
  }

  void closeWithError(Object error) {
    _closed = true;
    while (_waiters.isNotEmpty) {
      final w = _waiters.removeFirst();
      if (!w.isCompleted) {
        w.completeError(error);
      }
    }
    _items.clear();
  }

  void clear() => _items.clear();
}

/// Sesión autenticada Mi Home v2 en Dart puro (Login + CMTP + Offline Backfill).
class S400GattSession {
  S400GattSession({
    required this.link,
    required this.loginToken,
    this.framePacing = S400Constants.framePacing,
    Random? random,
  }) : _random = random ?? Random.secure();

  final S400GattLink link;
  final Uint8List loginToken;
  final Duration framePacing;
  final Random _random;

  final _queues = <String, _AsyncQueue<Uint8List>>{};
  final _subs = <StreamSubscription<Uint8List>>[];
  final _assembler = CmtpParcelAssembler();
  final _pendingEvents = Queue<S400CmtpEvent>();

  S400SessionKeys? _keys;
  int _txCounter = 1;
  int _tid = 1;
  bool _closed = false;

  S400SessionKeys? get sessionKeys => _keys;

  _AsyncQueue<Uint8List> _queueFor(String uuid) {
    return _queues.putIfAbsent(uuid, () {
      final q = _AsyncQueue<Uint8List>();
      _subs.add(link.notificationsFor(uuid).listen(q.add));
      return q;
    });
  }

  Future<S400SessionKeys> login({
    Duration timeout = S400Constants.authTimeout,
  }) async {
    if (loginToken.length != 12) {
      throw S400AuthException(
        'login_token debe tener 12 bytes (24 hex), recibidos ${loginToken.length}',
      );
    }

    final upnpQ = _queueFor(S400Constants.charUpnp);
    final avdtpQ = _queueFor(S400Constants.charAvdtp);
    _queueFor(S400Constants.charCmtp);
    _queueFor(S400Constants.charVend1A);

    final appRand = Uint8List.fromList(
      List.generate(16, (_) => _random.nextInt(256)),
    );

    await link.writeCharacteristic(
      S400Constants.charUpnp,
      S400Constants.cmdLogin,
    );
    await link.writeCharacteristic(
      S400Constants.charAvdtp,
      S400Constants.cmdSendKey,
    );

    final rdy1 = await avdtpQ.take(timeout);
    if (!bytesEqual(rdy1, S400Constants.rcvRdy)) {
      throw S400AuthException(
        'Esperado RCV_RDY tras CMD_SEND_KEY, recibido ${bytesToHex(rdy1)}',
      );
    }

    await _writeParcelFrames(S400Constants.charAvdtp, appRand);
    final ok1 = await avdtpQ.take(timeout);
    if (!bytesEqual(ok1, S400Constants.rcvOk)) {
      throw S400AuthException(
        'Esperado RCV_OK tras app_rand, recibido ${bytesToHex(ok1)}',
      );
    }

    final devRand = await _recvMultiFrame(avdtpQ, timeout);
    if (devRand.length != 16) {
      throw S400AuthException('dev_rand inválido (${devRand.length} bytes)');
    }
    final remoteInfo = await _recvMultiFrame(avdtpQ, timeout);

    final keys = S400Crypto.deriveLoginKeys(
      loginToken: loginToken,
      appRand: appRand,
      devRand: devRand,
    );
    final expectedRemote = S400Crypto.hmacSha256(
      keys.devKey,
      concatBytes([devRand, appRand]),
    );
    if (!bytesEqual(remoteInfo, expectedRemote)) {
      throw S400BadTokenException(
        'HMAC inválido: login_token incorrecto o rotado por Xiaomi Home.',
      );
    }

    final ourInfo = S400Crypto.hmacSha256(
      keys.appKey,
      concatBytes([appRand, devRand]),
    );

    await link.writeCharacteristic(
      S400Constants.charAvdtp,
      S400Constants.cmdSendInfo,
    );
    final rdy2 = await avdtpQ.take(timeout);
    if (!bytesEqual(rdy2, S400Constants.rcvRdy)) {
      throw S400AuthException(
        'Esperado RCV_RDY para SEND_INFO, recibido ${bytesToHex(rdy2)}',
      );
    }

    await _writeParcelFrames(S400Constants.charAvdtp, ourInfo);
    final ok2 = await avdtpQ.take(timeout);
    if (!bytesEqual(ok2, S400Constants.rcvOk)) {
      throw S400AuthException(
        'Esperado RCV_OK para SEND_INFO, recibido ${bytesToHex(ok2)}',
      );
    }

    final confirm = await upnpQ.take(timeout);
    if (!bytesEqual(confirm, S400Constants.cfmLoginOk)) {
      throw S400AuthException(
        'Login rechazado por la báscula: ${bytesToHex(confirm)}',
      );
    }

    _keys = keys;
    return keys;
  }

  Future<S400CmtpEvent?> nextEvent(Duration timeout) async {
    if (_pendingEvents.isNotEmpty) {
      return _pendingEvents.removeFirst();
    }
    return _readCmtpEvent(DateTime.now().add(timeout));
  }

  Future<void> sendMiot(
    Uint8List plaintext, {
    Duration timeout = S400Constants.authTimeout,
  }) async {
    final keys = _keys;
    if (keys == null) {
      throw S400AuthException('Sesión no autenticada.');
    }
    final encrypted = S400Crypto.encryptForDevice(keys, _txCounter, plaintext);
    _txCounter += 1;

    final ptype = _assembler.lastParcelType ?? 0x00;
    final parcel = buildOutboundParcelFrames(encrypted, parcelType: ptype);
    final vendQ = _queueFor(S400Constants.charVend1A)..clear();

    await link.writeCharacteristic(S400Constants.charVend1A, parcel.header);
    final rdy = await vendQ.take(timeout);
    if (!bytesEqual(rdy, S400Constants.rcvRdy)) {
      throw S400AuthException(
        'Esperado RCV_RDY en 0x1A, recibido ${bytesToHex(rdy)}',
      );
    }
    for (final frame in parcel.frames) {
      await link.writeCharacteristic(S400Constants.charVend1A, frame);
      if (framePacing > Duration.zero) {
        await Future<void>.delayed(framePacing);
      }
    }
    final ok = await vendQ.take(timeout);
    if (!bytesEqual(ok, S400Constants.rcvOk)) {
      throw S400AuthException(
        'Esperado RCV_OK en 0x1A, recibido ${bytesToHex(ok)}',
      );
    }
  }

  /// Solicita los registros almacenados en memoria interna de la S400
  /// sin enviar `end-of-reception` (`siid=9, aiid=2`).
  Future<List<S400StoredRecord>> requestOfflineData({
    Duration timeout = S400Constants.offlineReadTimeout,
  }) async {
    final tid = _tid;
    _tid = (_tid % 0xFFFF) + 1;
    await sendMiot(MiotProtocol.buildRequestOfflineData(tid));

    var deadline = DateTime.now().add(timeout);
    int? expected;
    final textParts = <String>[];
    var records = <S400StoredRecord>[];

    while (DateTime.now().isBefore(deadline) && !_closed) {
      final event = await _readCmtpEvent(deadline);
      if (event == null) break;

      if (event.type == S400CmtpEventType.actionReply) {
        final code = event.miot?.code ?? 0;
        if (code != 0) {
          throw S400AuthException('request-offline-data error code=$code');
        }
      } else if (event.type == S400CmtpEventType.offlineCount) {
        final val = event.miot?.values[3];
        if (val is int) {
          expected = val;
          if (expected == 0) break;
        }
      } else if (event.type == S400CmtpEventType.offlineRecords) {
        final str = event.miot?.values[1]?.toString() ?? '';
        if (str.isNotEmpty) {
          textParts.add(str);
          records = S400StoredRecord.parseRecords(textParts.join('_'));
        }
        if (expected != null && records.length >= expected) {
          break;
        }
        if (expected == null) {
          final shortDeadline = DateTime.now().add(
            const Duration(milliseconds: 800),
          );
          if (shortDeadline.isBefore(deadline)) {
            deadline = shortDeadline;
          }
        }
      } else {
        // Conservar eventos live/final intercalados sin perderlos
        _pendingEvents.add(event);
      }
    }

    return records;
  }

  Future<S400CmtpEvent?> _readCmtpEvent(DateTime deadline) async {
    final keys = _keys;
    if (keys == null) return null;
    final cmtpQ = _queueFor(S400Constants.charCmtp);

    while (!_closed) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) return null;

      Uint8List raw;
      try {
        raw = await cmtpQ.take(remaining);
      } on TimeoutException {
        return null;
      } on S400AuthException {
        if (_closed) return null;
        rethrow;
      }

      final res = _assembler.feed(raw);
      if (res.ackToWrite != null) {
        await link.writeCharacteristic(S400Constants.charCmtp, res.ackToWrite!);
      }
      if (res.completePayload == null) continue;

      final pt = S400Crypto.decryptCmtp(keys, res.completePayload!);
      if (pt == null) continue;
      return parseCmtpPlaintext(pt);
    }
    return null;
  }

  Future<void> _writeParcelFrames(String uuid, Uint8List data) async {
    final parcel = buildOutboundParcelFrames(data);
    for (final frame in parcel.frames) {
      await link.writeCharacteristic(uuid, frame);
      if (framePacing > Duration.zero) {
        await Future<void>.delayed(framePacing);
      }
    }
  }

  Future<Uint8List> _recvMultiFrame(
    _AsyncQueue<Uint8List> q,
    Duration timeout,
  ) async {
    final first = await q.take(timeout);
    if (first.length < 6 || first[0] != 0 || first[1] != 0 || first[2] != 0) {
      throw S400AuthException(
        'Cabecera multipaquete inesperada: ${bytesToHex(first)}',
      );
    }
    final expected = first[4] | (first[5] << 8);
    await link.writeCharacteristic(
      S400Constants.charAvdtp,
      S400Constants.rcvRdy,
    );
    final buf = <int>[];
    for (var i = 0; i < expected; i++) {
      final frame = await q.take(timeout);
      if (frame.length > 2) {
        buf.addAll(frame.sublist(2));
      }
    }
    await link.writeCharacteristic(
      S400Constants.charAvdtp,
      S400Constants.rcvOk,
    );
    return Uint8List.fromList(buf);
  }

  void markDisconnected([String reason = 'Conexión BLE GATT perdida']) {
    _closed = true;
    final err = S400AuthException(reason);
    for (final q in _queues.values) {
      q.closeWithError(err);
    }
  }

  Future<void> dispose() async {
    markDisconnected('Sesión GATT cancelada');
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
  }
}
