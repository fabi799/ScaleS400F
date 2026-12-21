package com.fabi799.scale_s400_local

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.fabi799.scale_s400_local/platform",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAndroidSdkInt" -> result.success(Build.VERSION.SDK_INT)
                "installApk" -> handleInstallApk(call.argument<String>("path"), result)
                else -> result.notImplemented()
            }
        }
    }

    private fun handleInstallApk(path: String?, result: MethodChannel.Result) {
        if (path.isNullOrBlank()) {
            result.error("INVALID_PATH", "Ruta de APK vacía.", null)
            return
        }
        try {
            val apkFile = File(path).canonicalFile
            if (!apkFile.exists() || !apkFile.isFile) {
                result.error("NOT_FOUND", "El archivo APK no existe.", null)
                return
            }

            val allowedRoots = listOfNotNull(
                File(cacheDir, "updates").canonicalPath,
                externalCacheDir?.let { File(it, "updates").canonicalPath },
            )
            val isInsideUpdatesDir = allowedRoots.any { root ->
                apkFile.path == root || apkFile.path.startsWith(root + File.separator)
            }
            if (!isInsideUpdatesDir) {
                result.error(
                    "FORBIDDEN_PATH",
                    "El APK debe residir en el directorio interno de actualizaciones.",
                    null,
                )
                return
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                !packageManager.canRequestPackageInstalls()
            ) {
                val settingsIntent = Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(settingsIntent)
                result.success("PERMISSION_REQUIRED")
                return
            }

            val apkUri = FileProvider.getUriForFile(
                this,
                "$packageName.update_fileprovider",
                apkFile,
            )
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(installIntent)
            result.success("LAUNCHED")
        } catch (e: Exception) {
            result.error("INSTALL_FAILED", e.message ?: "Error iniciando instalador APK.", null)
        }
    }
}
