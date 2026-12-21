import 'dart:convert';
import 'dart:io';

class ReleaseUpdateInfo {
  const ReleaseUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseUrl,
    this.notesSummary,
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseUrl;
  final String? notesSummary;
}

/// Comprobador manual (bajo demanda) de nuevas versiones en GitHub Releases.
/// Nunca envía telemetría ni se ejecuta en segundo plano sin acción del usuario.
class ReleaseUpdateChecker {
  const ReleaseUpdateChecker();

  static const String currentAppVersion = '1.0.2';
  static const String repoSlug = 'fabi799/ScaleS400F';
  static const String releasesPageUrl = 'https://github.com/$repoSlug/releases';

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
      final tag = json['tag_name']?.toString() ?? currentAppVersion;
      final htmlUrl = json['html_url']?.toString() ?? releasesPageUrl;
      final notes = json['body']?.toString().trim();

      return ReleaseUpdateInfo(
        currentVersion: currentAppVersion,
        latestVersion: tag,
        hasUpdate: isNewerVersion(currentAppVersion, tag),
        releaseUrl: htmlUrl,
        notesSummary: (notes != null && notes.length > 260)
            ? '${notes.substring(0, 260)}...'
            : notes,
      );
    } finally {
      client.close(force: true);
    }
  }
}
