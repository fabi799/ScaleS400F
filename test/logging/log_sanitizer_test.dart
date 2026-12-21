import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/logging/log_sanitizer.dart';

void main() {
  test('masks MAC addresses, ble_key, login_token and Bearer secrets', () {
    const raw =
        'Connecting to AA:BB:CC:DD:EE:FF with ble_key=0123456789abcdef0123456789abcdef '
        'login_token=00112233445566778899aabb Authorization: Bearer mySecretToken123';

    final sanitized = sanitizeLogMessage(raw);

    expect(sanitized, contains('AA:BB:**:**:**:FF'));
    expect(sanitized, isNot(contains('CC:DD:EE')));
    expect(sanitized, isNot(contains('0123456789abcdef0123456789abcdef')));
    expect(sanitized, isNot(contains('00112233445566778899aabb')));
    expect(sanitized, isNot(contains('mySecretToken123')));
    expect(sanitized, contains('Bearer [REDACTED]'));
  });

  test('M-03: masks LAN pairing URI data and 256-bit Base64 PSK secrets', () {
    const psk = 'YWJjZGVmZ2hpamtsbW5vcHFyc3R1dnd4eXowMTIzNDU=';
    const raw =
        'Paired with scales400sync://pair?data=eyJ2IjoxLCJrZXkiOiJzZWNyZXQifQ== '
        'using key $psk cleanly';

    final sanitized = sanitizeLogMessage(raw);
    expect(sanitized, contains('scales400sync://pair?data=[REDACTED]'));
    expect(sanitized, isNot(contains('eyJ2Ijox')));
    expect(sanitized, isNot(contains(psk)));
    expect(sanitized, contains('[REDACTED_BASE64_KEY]'));
  });
}
