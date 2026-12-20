import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/domain/models/user_profile.dart';
import 'package:scale_s400_local/domain/transport/mock_scale_transport.dart';

void main() {
  final profile = UserProfile(
    uuid: 'u-mock',
    name: 'Mock User',
    sex: Sex.male,
    birthDate: DateTime.utc(1992, 6, 15),
    heightCm: 178,
    updatedAtUtc: DateTime.utc(2026, 12, 20),
  );

  test('generates 12 months of realistic measurements with 50kHz > 250kHz', () {
    final mock = MockScaleTransport();
    final history = mock.generate12MonthHistory(
      profile: profile,
      endUtc: DateTime.utc(2026, 12, 20),
    );

    expect(history.length, greaterThan(220));
    expect(history.where((m) => m.isOutlier).length, 3);
    for (final m in history) {
      expect(m.impedance50khzOhm, isNotNull);
      expect(m.impedance250khzOhm, isNotNull);
      expect(m.impedance50khzOhm!, greaterThan(m.impedance250khzOhm!));
      expect(m.bodyScore, inInclusiveRange(40, 100));
    }
    mock.dispose();
  });

  test('live weigh-in stream emits readings and ends stabilized', () async {
    final mock = MockScaleTransport();
    final readings = await mock
        .startLiveWeighIn(profile: profile, referenceWeightKg: 77.0)
        .toList();

    expect(readings.length, greaterThan(5));
    expect(readings.last.isStable, isTrue);
    expect(readings.last.weightKg, inInclusiveRange(76.0, 78.0));
    await mock.dispose();
  });
}
