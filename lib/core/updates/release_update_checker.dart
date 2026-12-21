import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

class ReleaseAssetInfo {
  const ReleaseAssetInfo({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;
}

class ReleaseUpdateInfo {
  const ReleaseUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseUrl,
    this.notesSummary,
    this.androidAsset,
    this.windowsAsset,
    this.checksumAsset,
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseUrl;
  final String? notesSummary;
  final ReleaseAssetInfo? androidAsset;
  final ReleaseAssetInfo? windowsAsset;
  final ReleaseAssetInfo? checksumAsset;

  ReleaseAssetInfo? assetForCurrentPlatform() {
    if (Platform.isAndroid) return androidAsset;
    if (Platform.isWindows) return windowsAsset;
    return null;
  }
}

/// Comprobador manual (bajo demanda) de nuevas versiones en GitHub Releases.
/// Nunca envía telemetría ni se ejecuta en segundo plano sin acción del usuario.
class ReleaseUpdateChecker {
  const ReleaseUpdateChecker();

  static const String currentAppVersion = '1.0.5';
  static const String repoSlug = 'fabi799/ScaleS400F';
  static const String releasesPageUrl = 'https://github.com/$repoSlug/releases';

  static const Set<String> _trustedDownloadHosts = {
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
    'github-releases.githubusercontent.com',
  };

  /// Compara dos versiones SemVer (`1.0.0` vs `v1.1.0`).
  static bool isNewerVersion(String current, String latestTag) {
    List<int> parse(String raw) {
      final clean = raw
          .trim()
          .replaceFirst(RegExp(r'^[vV]'), '')
          .split('-')
          .first;
      final parts = clean.split('.');
      return List.generate(
        3,
        (i) => i < parts.length ? (int.tryParse(parts[i]) ?? 0) : 0,
      );
    }

    final c = parse(current);
    final l = parse(latestTag);
    for (var i = 0; i < 3; i++) {
      if (l[i] > c[i]) return true;
      if (l[i] < c[i]) return false;
    }
    return false;
  }

  /// Valida que la URL de descarga pertenece a hosts oficiales de GitHub Releases sobre HTTPS.
  static bool isTrustedDownloadUrl(
    Uri uri, {
    bool allowLocalhostForTest = false,
  }) {
    final host = uri.host.toLowerCase();
    if (allowLocalhostForTest &&
        (host == '127.0.0.1' || host == 'localhost') &&
        (uri.scheme == 'http' || uri.scheme == 'https')) {
      return true;
    }
    return uri.scheme == 'https' && _trustedDownloadHosts.contains(host);
  }

  /// Parsea la respuesta JSON de GitHub Releases seleccionando los binarios de Android/Windows y SHA256SUMS.txt.
  static ReleaseUpdateInfo parseReleaseJson(
    Map<String, dynamic> json, {
    String currentVersion = currentAppVersion,
  }) {
    final tag = json['tag_name']?.toString() ?? currentVersion;
    final htmlUrl = json['html_url']?.toString() ?? releasesPageUrl;
    final notes = json['body']?.toString().trim();

    final rawAssets = json['assets'] as List<dynamic>? ?? const [];
    final assets = <ReleaseAssetInfo>[];
    for (final entry in rawAssets) {
      if (entry is! Map<String, dynamic>) continue;
      final name = entry['name']?.toString().trim() ?? '';
      final url = entry['browser_download_url']?.toString().trim() ?? '';
      final size = (entry['size'] as num?)?.toInt() ?? 0;
      if (name.isEmpty || url.isEmpty) continue;
      assets.add(
        ReleaseAssetInfo(name: name, downloadUrl: url, sizeBytes: size),
      );
    }

    ReleaseAssetInfo? androidSigned;
    ReleaseAssetInfo? androidFallback;
    ReleaseAssetInfo? windowsPreferred;
    ReleaseAssetInfo? windowsFallback;
    ReleaseAssetInfo? checksumAsset;

    for (final asset in assets) {
      final lower = asset.name.toLowerCase();
      if (lower == 'sha256sums.txt') {
        checksumAsset = asset;
      } else if (lower.endsWith('.apk')) {
        if (!lower.contains('debug-signed') && androidSigned == null) {
          androidSigned = asset;
        }
        androidFallback ??= asset;
      } else if (lower.endsWith('.zip')) {
        if (lower.contains('windows') && windowsPreferred == null) {
          windowsPreferred = asset;
        }
        windowsFallback ??= asset;
      }
    }

    return ReleaseUpdateInfo(
      currentVersion: currentVersion,
      latestVersion: tag,
      hasUpdate: isNewerVersion(currentVersion, tag),
      releaseUrl: htmlUrl,
      notesSummary: (notes != null && notes.length > 500)
          ? '${notes.substring(0, 500)}...'
          : notes,
      androidAsset: androidSigned ?? androidFallback,
      windowsAsset: windowsPreferred ?? windowsFallback,
      checksumAsset: checksumAsset,
    );
  }

  /// Extrae el SHA-256 esperado (hex minúsculas) para [fileName] desde el contenido de `SHA256SUMS.txt`.
  static String? parseSha256ForFile(String checksumsContent, String fileName) {
    final targetBase = p.basename(fileName.trim());
    if (targetBase.isEmpty) return null;
    final pattern = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$');
    for (final rawLine in LineSplitter.split(checksumsContent)) {
      final match = pattern.firstMatch(rawLine.trim());
      if (match == null) continue;
      final hash = match.group(1)!.toLowerCase();
      final entryPath = match.group(2)!.trim();
      if (p.basename(entryPath) == targetBase) {
        return hash;
      }
    }
    return null;
  }

  Future<ReleaseUpdateInfo> checkLatestRelease() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client
          .getUrl(
            Uri.parse('https://api.github.com/repos/$repoSlug/releases/latest'),
          )
          .timeout(const Duration(seconds: 8));
      req.headers.set('Accept', 'application/vnd.github+json');
      req.headers.set('User-Agent', 'ScaleS400F/$currentAppVersion');

      final resp = await req.close().timeout(const Duration(seconds: 8));
      if (resp.statusCode == HttpStatus.notFound) {
        return const ReleaseUpdateInfo(
          currentVersion: currentAppVersion,
          latestVersion: currentAppVersion,
          hasUpdate: false,
          releaseUrl: releasesPageUrl,
          notesSummary: 'Aún no se ha publicado ningún GitHub Release. Crea el tag v1.0.0 para publicar la primera entrega.',
        );
      }
      if (resp.statusCode != HttpStatus.ok) {
        throw StateError('GitHub API devolvió HTTP ${resp.statusCode}');
      }

      final body = await utf8.decoder.bind(resp).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      return parseReleaseJson(json);
    } finally {
      client.close(force: true);
    }
  }
}
