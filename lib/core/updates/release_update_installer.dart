import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/digests/sha256.dart';

import 'release_update_checker.dart';

enum UpdateInstallPhase { downloading, verifying, installing }

class UpdateDownloadProgress {
  const UpdateDownloadProgress({
    required this.phase,
    required this.receivedBytes,
    required this.totalBytes,
  });

  final UpdateInstallPhase phase;
  final int receivedBytes;
  final int totalBytes;

  double? get fraction =>
      totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : null;
}

enum UpdateInstallStatus {
  launched,
  permissionRequired,
  manualExtractionRequired,
}

class UpdateInstallResult {
  const UpdateInstallResult({
    required this.status,
    required this.message,
    this.filePath,
  });

  final UpdateInstallStatus status;
  final String message;
  final String? filePath;
}

/// Descarga, verifica con SHA-256 e instala actualizaciones de GitHub Releases
/// en Android (APK mediante FileProvider + PackageInstaller) y Windows (ZIP portable).
class ReleaseUpdateInstaller {
  const ReleaseUpdateInstaller();

  static const MethodChannel _platformChannel = MethodChannel(
    'com.fabi799.scale_s400_local/platform',
  );

  static const int _maxChecksumBytes = 256 * 1024;

  Future<Directory> resolveUpdatesDirectory() async {
    final tempDir = await getTemporaryDirectory();
    final updatesDir = Directory(p.join(tempDir.path, 'updates'));
    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    }
    return updatesDir;
  }

  /// Descarga [asset] con progreso en streaming y verifica su SHA-256 contra
  /// [checksumAsset] (`SHA256SUMS.txt`) si está presente.
  Future<File> downloadAndVerifyAsset({
    required ReleaseAssetInfo asset,
    ReleaseAssetInfo? checksumAsset,
    Directory? targetDir,
    void Function(UpdateDownloadProgress progress)? onProgress,
    bool allowLocalhostForTest = false,
  }) async {
    final assetUri = Uri.parse(asset.downloadUrl);
    if (!ReleaseUpdateChecker.isTrustedDownloadUrl(
      assetUri,
      allowLocalhostForTest: allowLocalhostForTest,
    )) {
      throw StateError(
        'URL de descarga no confiable: ${assetUri.scheme}://${assetUri.host}',
      );
    }

    final dir = targetDir ?? await resolveUpdatesDirectory();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final safeName = p.basename(asset.name.trim());
    if (safeName.isEmpty || safeName == '.' || safeName == '..') {
      throw StateError('Nombre de archivo de actualización inválido.');
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    final partFile = File(p.join(dir.path, '$safeName.part'));
    final finalFile = File(p.join(dir.path, safeName));

    try {
      String? expectedSha256;
      if (checksumAsset != null) {
        final sumUri = Uri.parse(checksumAsset.downloadUrl);
        if (!ReleaseUpdateChecker.isTrustedDownloadUrl(
          sumUri,
          allowLocalhostForTest: allowLocalhostForTest,
        )) {
          throw StateError(
            'URL de SHA256SUMS.txt no confiable: ${sumUri.scheme}://${sumUri.host}',
          );
        }
        final sumContent = await _downloadSmallText(client, sumUri);
        expectedSha256 = ReleaseUpdateChecker.parseSha256ForFile(
          sumContent,
          safeName,
        );
      }

      if (await partFile.exists()) {
        await partFile.delete();
      }

      final req = await client
          .getUrl(assetUri)
          .timeout(const Duration(seconds: 15));
      req.headers.set(
        'User-Agent',
        'ScaleS400F/${ReleaseUpdateChecker.currentAppVersion}',
      );
      final resp = await req.close().timeout(const Duration(seconds: 20));
      if (resp.statusCode != HttpStatus.ok) {
        throw StateError(
          'Error descargando actualización: HTTP ${resp.statusCode}',
        );
      }

      final totalBytes = resp.contentLength > 0
          ? resp.contentLength
          : asset.sizeBytes;
      var receivedBytes = 0;

      final digest = SHA256Digest();
      final sink = partFile.openWrite();
      try {
        await for (final chunk in resp) {
          final bytes = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
          sink.add(bytes);
          digest.update(bytes, 0, bytes.length);
          receivedBytes += bytes.length;
          onProgress?.call(
            UpdateDownloadProgress(
              phase: UpdateInstallPhase.downloading,
              receivedBytes: receivedBytes,
              totalBytes: totalBytes,
            ),
          );
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      onProgress?.call(
        UpdateDownloadProgress(
          phase: UpdateInstallPhase.verifying,
          receivedBytes: receivedBytes,
          totalBytes: totalBytes,
        ),
      );

      final out = Uint8List(digest.digestSize);
      digest.doFinal(out, 0);
      final actualSha256 = _bytesToHex(out);

      if (expectedSha256 != null && actualSha256 != expectedSha256) {
        if (await partFile.exists()) {
          await partFile.delete();
        }
        throw StateError(
          'Error de integridad SHA-256: el archivo descargado no coincide con SHA256SUMS.txt.',
        );
      }

      if (await finalFile.exists()) {
        await finalFile.delete();
      }
      return await partFile.rename(finalFile.path);
    } catch (_) {
      if (await partFile.exists()) {
        try {
          await partFile.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Instala el paquete ya descargado y verificado según la plataforma.
  Future<UpdateInstallResult> installDownloadedUpdate(
    File file, {
    Future<void> Function()? beforeWindowsExit,
  }) async {
    if (!await file.exists()) {
      throw StateError('No se encontró el archivo descargado: ${file.path}');
    }

    if (Platform.isAndroid) {
      final result = await _platformChannel.invokeMethod<String>('installApk', {
        'path': file.path,
      });
      if (result == 'PERMISSION_REQUIRED') {
        return UpdateInstallResult(
          status: UpdateInstallStatus.permissionRequired,
          filePath: file.path,
          message:
              'Se ha abierto Ajustes de Android para permitir instalar aplicaciones desde ScaleS400F. '
              'Activa el permiso y vuelve aquí para pulsar "Instalar ahora".',
        );
      }
      return UpdateInstallResult(
        status: UpdateInstallStatus.launched,
        filePath: file.path,
        message: 'Instalador de Android abierto. Pulsa "Actualizar" en pantalla para completar la instalación.',
      );
    }

    if (Platform.isWindows) {
      return _installWindowsPortableZip(
        file,
        beforeWindowsExit: beforeWindowsExit,
      );
    }

    return UpdateInstallResult(
      status: UpdateInstallStatus.manualExtractionRequired,
      filePath: file.path,
      message: 'Actualización descargada y verificada en: ${file.path}',
    );
  }

  Future<UpdateInstallResult> _installWindowsPortableZip(
    File zipFile, {
    Future<void> Function()? beforeWindowsExit,
  }) async {
    final exePath = Platform.resolvedExecutable;
    final exeName = p.basename(exePath).toLowerCase();
    final appDir = File(exePath).parent.path;

    final canSelfReplace =
        exeName != 'flutter_tester.exe' && await _isDirectoryWritable(appDir);

    if (!canSelfReplace) {
      await Process.start('explorer.exe', [
        '/select,${zipFile.path}',
      ], mode: ProcessStartMode.detached);
      return UpdateInstallResult(
        status: UpdateInstallStatus.manualExtractionRequired,
        filePath: zipFile.path,
        message:
            'ZIP descargado y verificado en ${zipFile.path}. '
            'La carpeta de la app requiere permisos de escritura; extrae el ZIP sobre la carpeta de instalación.',
      );
    }

    final scriptFile = File(p.join(zipFile.parent.path, 'apply_update.ps1'));
    await scriptFile.writeAsString(_windowsUpdaterScript, flush: true);

    await beforeWindowsExit?.call();

    await Process.start('powershell.exe', [
      '-NoProfile',
      '-ExecutionPolicy',
      'Bypass',
      '-WindowStyle',
      'Hidden',
      '-File',
      scriptFile.path,
      '-ParentPid',
      '$pid',
      '-ZipPath',
      zipFile.path,
      '-AppDir',
      appDir,
      '-ExePath',
      exePath,
    ], mode: ProcessStartMode.detached);

    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 350), () => exit(0)),
    );

    return UpdateInstallResult(
      status: UpdateInstallStatus.launched,
      filePath: zipFile.path,
      message: 'Aplicando actualización y reiniciando ScaleS400F...',
    );
  }

  Future<bool> _isDirectoryWritable(String dirPath) async {
    final probe = File(
      p.join(
        dirPath,
        '.scale_update_probe_${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    try {
      await probe.writeAsString('ok', flush: true);
      await probe.delete();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String> _downloadSmallText(HttpClient client, Uri uri) async {
    final req = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    req.headers.set(
      'User-Agent',
      'ScaleS400F/${ReleaseUpdateChecker.currentAppVersion}',
    );
    final resp = await req.close().timeout(const Duration(seconds: 10));
    if (resp.statusCode != HttpStatus.ok) {
      throw StateError(
        'No se pudo descargar SHA256SUMS.txt (HTTP ${resp.statusCode})',
      );
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in resp) {
      if (builder.length + chunk.length > _maxChecksumBytes) {
        throw StateError('SHA256SUMS.txt supera el tamaño máximo permitido.');
      }
      builder.add(chunk);
    }
    return utf8.decode(builder.takeBytes(), allowMalformed: true);
  }

  static String _bytesToHex(Uint8List bytes) {
    final buf = StringBuffer();
    for (final b in bytes) {
      buf.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  static const String _windowsUpdaterScript = r'''
param(
  [Parameter(Mandatory=$true)][int]$ParentPid,
  [Parameter(Mandatory=$true)][string]$ZipPath,
  [Parameter(Mandatory=$true)][string]$AppDir,
  [Parameter(Mandatory=$true)][string]$ExePath
)

$ErrorActionPreference = 'Stop'

for ($i = 0; $i -lt 30; $i++) {
  if (-not (Get-Process -Id $ParentPid -ErrorAction SilentlyContinue)) { break }
  Start-Sleep -Milliseconds 500
}

$StageDir = Join-Path ([System.IO.Path]::GetDirectoryName($ZipPath)) ("staging_" + [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds())
try {
  Expand-Archive -LiteralPath $ZipPath -DestinationPath $StageDir -Force
  $copied = $false
  for ($attempt = 0; $attempt -lt 3; $attempt++) {
    try {
      Copy-Item -Path (Join-Path $StageDir '*') -Destination $AppDir -Recurse -Force
      $copied = $true
      break
    } catch {
      Start-Sleep -Seconds 1
    }
  }
  if ($copied -and (Test-Path -LiteralPath $ExePath)) {
    Start-Process -FilePath $ExePath -WorkingDirectory $AppDir
  }
} finally {
  Remove-Item -LiteralPath $StageDir -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $ZipPath -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $PSCommandPath -Force -ErrorAction SilentlyContinue
}
''';
}
