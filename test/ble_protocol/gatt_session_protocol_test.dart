import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/ble_protocol/gatt_session_protocol.dart';
import 'package:scale_s400_local/domain/ble_protocol/miot_protocol.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_constants.dart';
import 'package:scale_s400_local/domain/ble_protocol/s400_crypto.dart';

/// Simulador en Dart puro del lado báscula S400 para validar el handshake
/// Mi Home v2, CMTP live/final y MIoT offline backfill sin hardware BLE.
class _FakeS400Scale implements S400GattLink {
  _FakeS400Scale(this.token);

  final Uint8List token;
  final _controllers = <String, StreamController<Uint8List>>{};
  final _devRand = Uint8List.fromList(List.generate(16, (i) => 0xA0 + i));
  final List<Uint8List> decryptedAppCommands = [];

  Uint8List? _appRand;
  S400SessionKeys? _keys;
  int _rxExpected = 0;
  final List<int> _rxBuf = [];
  String _phase = 'idle';
  int _devTxIter = 1;
  bool loginCompleted = false;

  void Function(Uint8List plaintext)? onAppMiotMessage;

  StreamController<Uint8List> _ctrl(String uuid) =>
      _controllers.putIfAbsent(uuid, () => StreamController.broadcast());

  @override
  Stream<Uint8List> notificationsFor(String charUuid) => _ctrl(charUuid).stream;

  void _emit(String uuid, Uint8List data) => _ctrl(uuid).add(data);

  @override
  Future<void> writeCharacteristic(String charUuid, Uint8List data) async {
    if (charUuid == S400Constants.charUpnp) {
      if (bytesEqual(data, S400Constants.cmdLogin)) {
        _phase = 'await_key_hdr';
      }
      return;
    }

    if (charUuid == S400Constants.charAvdtp) {
      if (_phase == 'await_key_hdr' &&
          bytesEqual(data, S400Constants.cmdSendKey)) {
        _phase = 'recv_app_rand';
        _rxExpected = 1;
        _rxBuf.clear();
        _emit(S400Constants.charAvdtp, S400Constants.rcvRdy);
        return;
      }
      if (_phase == 'recv_app_rand') {
        _rxBuf.addAll(data.sublist(2));
        if (data[0] >= _rxExpected) {
          _appRand = Uint8List.fromList(_rxBuf);
          _emit(S400Constants.charAvdtp, S400Constants.rcvOk);
          _keys = S400Crypto.deriveLoginKeys(
            loginToken: token,
            appRand: _appRand!,
            devRand: _devRand,
          );
          // Enviar dev_rand header
          _phase = 'send_dev_rand';
          _emit(
            S400Constants.charAvdtp,
            Uint8List.fromList([0, 0, 0, 0x0b, 1, 0]),
          );
        }
        return;
      }
      if (_phase == 'send_dev_rand' && bytesEqual(data, S400Constants.rcvRdy)) {
        _emit(S400Constants.charAvdtp, Uint8List.fromList([1, 0, ..._devRand]));
        return;
      }
      if (_phase == 'send_dev_rand' && bytesEqual(data, S400Constants.rcvOk)) {
        _phase = 'send_remote_info';
        _emit(
          S400Constants.charAvdtp,
          Uint8List.fromList([0, 0, 0, 0x0a, 2, 0]),
        );
        return;
      }
      if (_phase == 'send_remote_info' &&
          bytesEqual(data, S400Constants.rcvRdy)) {
        final remoteInfo = S400Crypto.hmacSha256(
          _keys!.devKey,
          concatBytes([_devRand, _appRand!]),
        );
        final parcel = buildOutboundParcelFrames(remoteInfo);
        for (final f in parcel.frames) {
          _emit(S400Constants.charAvdtp, f);
        }
        return;
      }
      if (_phase == 'send_remote_info' &&
          bytesEqual(data, S400Constants.rcvOk)) {
        _phase = 'await_our_info_hdr';
        return;
      }
      if (_phase == 'await_our_info_hdr' &&
          bytesEqual(data, S400Constants.cmdSendInfo)) {
        _phase = 'recv_our_info';
        _rxExpected = 2;
        _rxBuf.clear();
        _emit(S400Constants.charAvdtp, S400Constants.rcvRdy);
        return;
      }
      if (_phase == 'recv_our_info') {
        _rxBuf.addAll(data.sublist(2));
        if (data[0] >= _rxExpected) {
          _emit(S400Constants.charAvdtp, S400Constants.rcvOk);
          final expected = S400Crypto.hmacSha256(
            _keys!.appKey,
            concatBytes([_appRand!, _devRand]),
          );
          if (bytesEqual(_rxBuf, expected)) {
            loginCompleted = true;
            _phase = 'logged_in';
            _emit(S400Constants.charUpnp, S400Constants.cfmLoginOk);
          } else {
            _emit(S400Constants.charUpnp, S400Constants.cfmLoginErr);
          }
        }
        return;
      }
    }

    if (charUuid == S400Constants.charVend1A) {
      if (data.length >= 6 && data[0] == 0 && data[1] == 0 && data[2] == 0) {
        _rxExpected = data[4];
        _rxBuf.clear();
        _emit(S400Constants.charVend1A, S400Constants.rcvRdy);
      } else if (data.length >= 2) {
        _rxBuf.addAll(data.sublist(2));
        if (data[0] >= _rxExpected) {
          _emit(S400Constants.charVend1A, S400Constants.rcvOk);
          final raw = Uint8List.fromList(_rxBuf);
          final reverse = S400SessionKeys(
            devKey: _keys!.appKey,
            appKey: _keys!.devKey,
            devIv: _keys!.appIv,
            appIv: _keys!.devIv,
          );
          final pt = S400Crypto.decryptCmtp(reverse, raw);
          if (pt != null) {
            decryptedAppCommands.add(pt);
            onAppMiotMessage?.call(pt);
          }
        }
      }
    }
  }

  void sendCmtpPlaintext(Uint8List plaintext) {
    final reverse = S400SessionKeys(
      devKey: _keys!.appKey,
      appKey: _keys!.devKey,
      devIv: _keys!.appIv,
      appIv: _keys!.devIv,
    );
    final raw = S400Crypto.encryptForDevice(reverse, _devTxIter++, plaintext);
    final parcel = buildOutboundParcelFrames(raw, parcelType: 0x03);
    _emit(S400Constants.charCmtp, parcel.header);
    for (final f in parcel.frames) {
      _emit(S400Constants.charCmtp, f);
    }
  }

  void sendCsv(String csv) {
    final pt = concatBytes([
      hexToBytes('002001000708010001010001a0'),
      Uint8List.fromList(ascii.encode(csv)),
    ]);
    sendCmtpPlaintext(pt);
  }

  Future<void> close() async {
    for (final c in _controllers.values) {
      await c.close();
    }
  }
}

Uint8List _buildMiotEvent(int siid, int eiid, int piid, int type, Object val) {
  final msg = MiotProtocol.buildAction(
    tid: 7,
    siid: siid,
    aiid: eiid,
    args: [MiotArg(piid: piid, type: type, value: val)],
  );
  msg[4] = S400Constants.miotOpEvent;
  return msg;
}

void main() {
  final token = hexToBytes('00112233445566778899aabb');
  final finalCsv =
      '0,2,1,905,1,2,1760607000,${List.filled(23, '0').join(',')},4890,4413';
  const storedRecord =
      '42,123456789,1,1,750,64,1,1790000000,200,565,580,32,7,170,310,231,700,'
      '-10,-50,-40,11,1666,4,38,82,753,43,150,600,435,128,5200,4750';

  test(
    'completes Mi Home v2 login, streams live/final and parses impedances',
    () async {
      final scale = _FakeS400Scale(token);
      final session = S400GattSession(
        link: scale,
        loginToken: token,
        framePacing: Duration.zero,
      );

      await session.login(timeout: const Duration(seconds: 2));
      expect(scale.loginCompleted, isTrue);

      scale.sendCsv('812,0');
      scale.sendCsv('905,1');
      scale.sendCsv(finalCsv);

      final ev1 = await session.nextEvent(const Duration(seconds: 1));
      final ev2 = await session.nextEvent(const Duration(seconds: 1));
      final ev3 = await session.nextEvent(const Duration(seconds: 1));

      expect(ev1?.type, S400CmtpEventType.live);
      expect(ev1?.weightKg, closeTo(81.2, 0.05));
      expect(ev1?.isStable, isFalse);

      expect(ev2?.type, S400CmtpEventType.live);
      expect(ev2?.weightKg, closeTo(90.5, 0.05));
      expect(ev2?.isStable, isTrue);

      expect(ev3?.type, S400CmtpEventType.finalFrame);
      expect(ev3?.profileSlot, 2);
      expect(ev3?.weightKg, closeTo(90.5, 0.05));
      expect(ev3?.impedance50khzOhm, closeTo(489.0, 0.05));
      expect(ev3?.impedance250khzOhm, closeTo(441.3, 0.05));

      await session.dispose();
      await scale.close();
    },
  );

  test('throws S400BadTokenException on wrong login_token', () async {
    final scale = _FakeS400Scale(token);
    final session = S400GattSession(
      link: scale,
      loginToken: Uint8List(12),
      framePacing: Duration.zero,
    );

    await expectLater(
      session.login(timeout: const Duration(seconds: 2)),
      throwsA(isA<S400BadTokenException>()),
    );

    await session.dispose();
    await scale.close();
  });

  test('requests offline records without deleting them and preserves live frames', () async {
    final scale = _FakeS400Scale(token);
    final session = S400GattSession(
      link: scale,
      loginToken: token,
      framePacing: Duration.zero,
    );

    await session.login(timeout: const Duration(seconds: 2));

    scale.onAppMiotMessage = (msg) {
      expect(msg, equals(MiotProtocol.buildRequestOfflineData(1)));
      // Action reply OK
      scale.sendCmtpPlaintext(hexToBytes('05200100060000'));
      // Count = 2
      scale.sendCmtpPlaintext(
        _buildMiotEvent(9, 2, 3, S400Constants.miotTypeUint8, 2),
      );
      // Trama live intercalada: no debe perderse
      scale.sendCsv('700,0');
      // 2 registros separados por "_"
      final two =
          '${storedRecord}_${storedRecord.replaceFirst('1790000000', '1790000100')}';
      scale.sendCmtpPlaintext(
        _buildMiotEvent(9, 1, 1, S400Constants.miotTypeString, two),
      );
    };

    final records = await session.requestOfflineData(
      timeout: const Duration(seconds: 2),
    );
    expect(records.length, 2);
    expect(records.map((r) => r.deviceTimestamp), [1790000000, 1790000100]);
    // Verificar que solo se envió 1 comando (NO se envió siid=9, aiid=2)
    expect(scale.decryptedAppCommands.length, 1);

    final interleaved = await session.nextEvent(const Duration(seconds: 1));
    expect(interleaved?.type, S400CmtpEventType.live);
    expect(interleaved?.weightKg, closeTo(70.0, 0.05));

    await session.dispose();
    await scale.close();
  });
}
