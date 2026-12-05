package org.supass.ai_su_pass.core.update

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * 应用内更新安装桥。
 *
 * 只做两件事：把下载好的 APK 交给系统安装器；以及引导用户打开
 * 「安装未知应用」权限页（Android 8+ 首次安装必须用户手动放行）。
 *
 * 下载在 Dart 侧用 Dio 完成，本桥不碰网络，也不持有下载状态。
 * 安装结果系统以 toast 呈现，无法同步回 Dart，故 install 只返回
 * 「intent 是否已成功发出」。
 */
internal class ApkInstallBridge(private val context: Context) : MethodChannel.MethodCallHandler {

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "install" -> install(call.argument<String>("path"), result)
            "canInstallUnknownApps" -> result.success(canInstallUnknownApps())
            "openUnknownSourceSettings" -> openUnknownSourceSettings(result)
            else -> result.notImplemented()
        }
    }

    private fun install(path: String?, result: MethodChannel.Result) {
        if (path.isNullOrBlank()) {
            result.success(false)
            return
        }
        val apk = File(path)
        if (!apk.exists()) {
            result.success(false)
            return
        }
        val launched = runCatching {
            val uri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                FileProvider.getUriForFile(
                    context,
                    "${context.packageName}.fileprovider",
                    apk,
                )
            } else {
                Uri.fromFile(apk)
            }
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            true
        }.getOrElse {
            Log.e(TAG, "install apk failed", it)
            false
        }
        result.success(launched)
    }

    private fun canInstallUnknownApps(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            context.packageManager.canRequestPackageInstalls()

    private fun openUnknownSourceSettings(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.success(false)
            return
        }
        val opened = runCatching {
            val intent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${context.packageName}"),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            true
        }.getOrElse {
            Log.e(TAG, "open unknown source settings failed", it)
            false
        }
        result.success(opened)
    }

    companion object {
        private const val TAG = "ApkInstallBridge"
        const val CHANNEL_NAME = "org.supass.ai_su_pass/apk_install"
    }
}
