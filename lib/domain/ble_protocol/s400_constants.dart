import 'dart:typed_data';

/// Constantes y helpers puros del protocolo BLE Xiaomi Scale S400
/// (`MJTZC01YM` / `yunmai.scales.ms104`, fw verificado `2.1.1_0006`).
class S400Constants {
  const S400Constants._();

  // Servicio MiBeacon / Mi Home Auth (0xFE95)
  static const String miBeaconServiceUuid =
      '0000fe95-0000-1000-8000-00805f9b34fb';

  // Características GATT del servicio 0xFE95
  static const String charUpnp = '00000010-0000-1000-8000-00805f9b34fb';
  static const String charAvctp = '00000017-0000-1000-8000-00805f9b34fb';
  static const String charAvdtp = '00000019-0000-1000-8000-00805f9b34fb';
  static const String charVend1A = '0000001a-0000-1000-8000-00805f9b34fb';
  static const String charCmtp = '0000001b-0000-1000-8000-00805f9b34fb';
  static const String charVend1C = '0000001c-0000-1000-8000-00805f9b34fb';

  static const List<String> notifyCharacteristicUuids = [
    charUpnp,
    charAvdtp,
    charAvctp,
    charVend1A,
    charCmtp,
    charVend1C,
  ];

  // Product IDs conocidos de variantes S400 (bytes 2..3 LE de 0xFE95)
  static const Set<int> s400ProductIds = {0x30D9, 0x3BD5, 0x48CF, 0x4B05};

  // Objeto TLV MiBeacon específico de S400
  static const int s400ObjectId = 0x6E16;

  // Opcodes de autenticación Mi Home v2
  static final Uint8List cmdLogin = hexToBytes('24000000');
  static final Uint8List cmdSendKey = hexToBytes('0000000b0100');
  static final Uint8List cmdSendInfo = hexToBytes('0000000a0200');
  static final Uint8List rcvRdy = hexToBytes('00000101');
  static final Uint8List rcvOk = hexToBytes('00000100');
  static final Uint8List cfmLoginOk = hexToBytes('21000000');
  static final Uint8List cfmLoginErr = hexToBytes('23000000');
  static final List<Uint8List> authErrors = [
    hexToBytes('e0000000'),
    hexToBytes('e1000000'),
    hexToBytes('e2000000'),
    hexToBytes('e3000000'),
  ];

  // Constantes MIoT-over-BLE (servicio offline siid=9)
  static const int miotOpAction = 0x05;
  static const int miotOpActionReply = 0x06;
  static const int miotOpEvent = 0x07;

  static const int miotTypeUint8 = 0x1;
  static const int miotTypeUint32 = 0x5;
  static const int miotTypeString = 0xA;

  static const int siidOffline = 9;
  static const int aiidRequestOffline = 1;
  static const int eiidOfflineRecords = 1;
  static const int eiidOfflineCount = 2;
  static const int piidOnlyUploadCount = 4;

  // Tiempos y resiliencia BLE
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration authTimeout = Duration(seconds: 6);
  static const Duration offlineReadTimeout = Duration(seconds: 10);
  static const Duration afterWeighInDelay = Duration(seconds: 12);
  static const Duration framePacing = Duration(milliseconds: 25);
  static const Duration backoffMin = Duration(seconds: 5);
  static const Duration backoffMax = Duration(seconds: 120);
}

String normalizeHex(String raw) {
  return raw.replaceAll(RegExp(r'[\s:-]'), '').toLowerCase();
}

String normalizeMac(String raw) {
  final hex = normalizeHex(raw).toUpperCase();
  if (hex.length != 12) return raw.trim().toUpperCase();
  final parts = <String>[];
  for (var i = 0; i < 12; i += 2) {
    parts.add(hex.substring(i, i + 2));
  }
  return parts.join(':');
}

bool isValidMac(String raw) {
  final hex = normalizeHex(raw);
  return RegExp(r'^[0-9a-f]{12}$').hasMatch(hex);
}

bool isValidBleKey(String raw) {
  final hex = normalizeHex(raw);
  return RegExp(r'^[0-9a-f]{32}$').hasMatch(hex);
}

bool isValidLoginToken(String raw) {
  final hex = normalizeHex(raw);
  return RegExp(r'^[0-9a-f]{24}$').hasMatch(hex);
}

Uint8List hexToBytes(String hex) {
  final clean = normalizeHex(hex);
  if (clean.length.isOdd) {
    throw FormatException('Hex string must have even length: ${clean.length}');
  }
  final out = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(clean.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

String bytesToHex(List<int> bytes) {
  final sb = StringBuffer();
  for (final b in bytes) {
    sb.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return sb.toString();
}

bool bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Uint8List concatBytes(List<List<int>> chunks) {
  var total = 0;
  for (final c in chunks) {
    total += c.length;
  }
  final out = Uint8List(total);
  var offset = 0;
  for (final c in chunks) {
    out.setRange(offset, offset + c.length, c);
    offset += c.length;
  }
  return out;
}
