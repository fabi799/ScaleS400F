import 'package:flutter_test/flutter_test.dart';
import 'package:scale_s400_local/core/updates/release_update_checker.dart';

void main() {
  group('ReleaseUpdateChecker.isNewerVersion', () {
    test('detects patch, minor and major updates with or without v prefix', () {
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v1.0.1'), isTrue);
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v1.2.0'), isTrue);
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v2.0.0'), isTrue);
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', '1.0.1'), isTrue);
      expect(ReleaseUpdateChecker.isNewerVersion('1.2.3', 'V1.2.4'), isTrue);
    });

    test('returns false for equal or older versions', () {
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v1.0.0'), isFalse);
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', '1.0.0'), isFalse);
      expect(ReleaseUpdateChecker.isNewerVersion('1.0.0', '0.9.9'), isFalse);
      expect(ReleaseUpdateChecker.isNewerVersion('1.2.0', 'v1.1.9'), isFalse);
      expect(ReleaseUpdateChecker.isNewerVersion('2.0.0', 'v1.9.9'), isFalse);
    });

    test('ignores pre-release suffix when comparing base semver', () {
      expect(
        ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v1.1.0-beta.1'),
        isTrue,
      );
      expect(
        ReleaseUpdateChecker.isNewerVersion('1.0.0', 'v1.0.0-rc.1'),
        isFalse,
      );
    });
  });
}
