import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:scale_s400_local/core/updates/release_update_checker.dart';
import 'package:scale_s400_local/core/updates/release_update_installer.dart';

String _sha256Hex(List<int> bytes) {
  final digest = SHA256Digest();
  final data = Uint8List.fromList(bytes);
  digest.update(data, 0, data.length);
  final out = Uint8List(digest.digestSize);
  digest.doFinal(out, 0);
  return out.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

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

  group('ReleaseUpdateChecker release assets & checksums', () {
    test(
      'parseReleaseJson prefers signed APK, Windows ZIP and SHA256SUMS.txt',
      () {
        final info = ReleaseUpdateChecker.parseReleaseJson({
          'tag_name': 'v1.0.5',
          'html_url':
              'https://github.com/fabi799/ScaleS400F/releases/tag/v1.0.5',
          'body': 'Auto-updater añadido',
          'assets': [
            {
              'name': 'ScaleS400Local-android-1.0.5-debug-signed.apk',
              'browser_download_url': 'https://github.com/fabi799/ScaleS400F/releases/download/v1.0.5/ScaleS400Local-android-1.0.5-debug-signed.apk',
              'size': 1000,
            },
            {
              'name': 'ScaleS400Local-android-1.0.5.apk',
              'browser_download_url': 'https://github.com/fabi799/ScaleS400F/releases/download/v1.0.5/ScaleS400Local-android-1.0.5.apk',
              'size': 2048,
            },
            {
              'name': 'ScaleS400Local-windows-x64-1.0.5.zip',
              'browser_download_url': 'https://github.com/fabi799/ScaleS400F/releases/download/v1.0.5/ScaleS400Local-windows-x64-1.0.5.zip',
              'size': 4096,
            },
            {
              'name': 'SHA256SUMS.txt',
              'browser_download_url': 'https://github.com/fabi799/ScaleS400F/releases/download/v1.0.5/SHA256SUMS.txt',
              'size': 256,
            },
          ],
        }, currentVersion: '1.0.4');

        expect(info.hasUpdate, isTrue);
        expect(info.androidAsset?.name, 'ScaleS400Local-android-1.0.5.apk');
        expect(info.windowsAsset?.name, 'ScaleS400Local-windows-x64-1.0.5.zip');
        expect(info.checksumAsset?.name, 'SHA256SUMS.txt');
      },
    );

    test('parseSha256ForFile parses standard and binary sha256sum formats', () {
      const hashA =
          '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
      const hashB =
          'ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789';
      const content =
          '$hashA  ScaleS400Local-android-1.0.5.apk\n'
          '$hashB *./ScaleS400Local-windows-x64-1.0.5.zip\n';

      expect(
        ReleaseUpdateChecker.parseSha256ForFile(
          content,
          'ScaleS400Local-android-1.0.5.apk',
        ),
        hashA,
      );
      expect(
        ReleaseUpdateChecker.parseSha256ForFile(
          content,
          'ScaleS400Local-windows-x64-1.0.5.zip',
        ),
        hashB.toLowerCase(),
      );
      expect(
        ReleaseUpdateChecker.parseSha256ForFile(content, 'missing.apk'),
        isNull,
      );
    });

    test('isTrustedDownloadUrl enforces HTTPS on official GitHub hosts', () {
      expect(
        ReleaseUpdateChecker.isTrustedDownloadUrl(
          Uri.parse(
            'https://github.com/fabi799/ScaleS400F/releases/download/v1.0.5/app.apk',
          ),
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateChecker.isTrustedDownloadUrl(
          Uri.parse(
            'https://objects.githubusercontent.com/github-production/x',
          ),
        ),
        isTrue,
      );
      expect(
        ReleaseUpdateChecker.isTrustedDownloadUrl(
          Uri.parse('http://github.com/fabi799/ScaleS400F/app.apk'),
        ),
        isFalse,
      );
      expect(
        ReleaseUpdateChecker.isTrustedDownloadUrl(
          Uri.parse('https://evil.example.com/app.apk'),
        ),
        isFalse,
      );
    });
  });

  group('ReleaseUpdateInstaller.downloadAndVerifyAsset', () {
    late HttpServer server;
    late Directory tempDir;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      tempDir = await Directory.systemTemp.createTemp('scale_updater_test_');
    });

    tearDown(() async {
      await server.close(force: true);
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('downloads asset, reports progress and validates SHA-256', () async {
      final payload = utf8.encode('fake-apk-binary-payload-for-sha256-check');
      final validHash = _sha256Hex(payload);

      server.listen((req) async {
        if (req.uri.path == '/SHA256SUMS.txt') {
          req.response
            ..statusCode = HttpStatus.ok
            ..write('$validHash  ScaleS400Local-android-1.0.5.apk\n');
          await req.response.close();
        } else if (req.uri.path == '/ScaleS400Local-android-1.0.5.apk') {
          req.response
            ..statusCode = HttpStatus.ok
            ..contentLength = payload.length
            ..add(payload);
          await req.response.close();
        } else {
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
        }
      });

      final baseUrl = 'http://127.0.0.1:${server.port}';
      final phases = <UpdateInstallPhase>[];

      const installer = ReleaseUpdateInstaller();
      final downloaded = await installer.downloadAndVerifyAsset(
        asset: ReleaseAssetInfo(
          name: 'ScaleS400Local-android-1.0.5.apk',
          downloadUrl: '$baseUrl/ScaleS400Local-android-1.0.5.apk',
          sizeBytes: payload.length,
        ),
        checksumAsset: ReleaseAssetInfo(
          name: 'SHA256SUMS.txt',
          downloadUrl: '$baseUrl/SHA256SUMS.txt',
          sizeBytes: 128,
        ),
        targetDir: tempDir,
        allowLocalhostForTest: true,
        onProgress: (p) => phases.add(p.phase),
      );

      expect(await downloaded.exists(), isTrue);
      expect(await downloaded.readAsBytes(), payload);
      expect(phases, contains(UpdateInstallPhase.downloading));
      expect(phases, contains(UpdateInstallPhase.verifying));
    });

    test(
      'rejects mismatched SHA-256 and deletes temporary .part file',
      () async {
        final payload = utf8.encode('corrupted-or-tampered-apk-bytes');
        const wrongHash =
            'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';

        server.listen((req) async {
          if (req.uri.path == '/SHA256SUMS.txt') {
            req.response
              ..statusCode = HttpStatus.ok
              ..write('$wrongHash  ScaleS400Local-android-1.0.5.apk\n');
            await req.response.close();
          } else {
            req.response
              ..statusCode = HttpStatus.ok
              ..add(payload);
            await req.response.close();
          }
        });

        final baseUrl = 'http://127.0.0.1:${server.port}';
        const installer = ReleaseUpdateInstaller();

        await expectLater(
          () => installer.downloadAndVerifyAsset(
            asset: ReleaseAssetInfo(
              name: 'ScaleS400Local-android-1.0.5.apk',
              downloadUrl: '$baseUrl/ScaleS400Local-android-1.0.5.apk',
              sizeBytes: payload.length,
            ),
            checksumAsset: ReleaseAssetInfo(
              name: 'SHA256SUMS.txt',
              downloadUrl: '$baseUrl/SHA256SUMS.txt',
              sizeBytes: 128,
            ),
            targetDir: tempDir,
            allowLocalhostForTest: true,
          ),
          throwsA(isA<StateError>()),
        );

        final remaining = await tempDir.list().toList();
        expect(remaining, isEmpty);
      },
    );
  });
}
