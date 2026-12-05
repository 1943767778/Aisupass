package org.supass.ai_su_pass.core.shizuku

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import rikka.shizuku.Shizuku

/**
 * Shizuku 权限桥接。
 *
 * 只回答三件事：服务在不在、本应用有没有授权、申请授权与跳转入口。
 * 不在这里执行命令——命令走 [ShizukuShellChannel]，由统一的 shell 通道出口调度。
 *
 * 权限申请的结果不会同步回到调用方：用户在 Shizuku 的对话框里点「允许」之后
 * 才生效。Dart 侧在应用回到前台时重新读一次 [status] 即可拿到真实结果。
 */
internal class ShizukuBridge(private val context: Context) : MethodChannel.MethodCallHandler {

    private val mainHandler = Handler(Looper.getMainLooper())

    /** 只是为了让 Shizuku 的回调有地方落；结果由 Dart 回前台后重新探测。 */
    private val permissionListener = Shizuku.OnRequestPermissionResultListener {
            requestCode, grantResult ->
        Log.i(
            TAG,
            "Shizuku permission result requestCode=$requestCode granted=" +
                "${grantResult == PackageManager.PERMISSION_GRANTED}",
        )
    }

    init {
        runCatching { Shizuku.addRequestPermissionResultListener(permissionListener) }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status())
            "requestPermission" -> requestPermission(result)
            "openApp" -> openApp(result)
            else -> result.notImplemented()
        }
    }

    private fun status(): Map<String, Any> {
        val running = runCatching { Shizuku.pingBinder() }.getOrDefault(false)
        if (!running) {
            return packed(
                running = false,
                granted = false,
                uid = UNKNOWN_UID,
                reason = REASON_NOT_INSTALLED,
            )
        }
        val granted = runCatching {
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
        if (!granted) {
            return packed(
                running = true,
                granted = false,
                uid = UNKNOWN_UID,
                reason = REASON_NOT_GRANTED,
            )
        }
        val uid = runCatching { Shizuku.getUid().toLong() }.getOrDefault(UNKNOWN_UID)
        return packed(running = true, granted = true, uid = uid, reason = "")
    }

    private fun requestPermission(result: MethodChannel.Result) {
        // Shizuku 要求在主线程申请，MethodChannel 的调用线程不保证是主线程。
        mainHandler.post {
            val accepted = runCatching {
                if (!Shizuku.pingBinder()) {
                    false
                } else if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) {
                    true
                } else {
                    Shizuku.requestPermission(PERMISSION_REQUEST_CODE)
                    true
                }
            }.getOrDefault(false)
            result.success(accepted)
        }
    }

    private fun openApp(result: MethodChannel.Result) {
        val intent = runCatching {
            context.packageManager.getLaunchIntentForPackage(SHIZUKU_PACKAGE)
        }.getOrNull()
        if (intent == null) {
            result.success(false)
            return
        }
        runCatching {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            result.success(true)
        }.getOrElse {
            result.success(false)
        }
    }

    fun dispose() {
        runCatching { Shizuku.removeRequestPermissionResultListener(permissionListener) }
    }

    private fun packed(
        running: Boolean,
        granted: Boolean,
        uid: Long,
        reason: String,
    ): Map<String, Any> = mapOf(
        "serviceRunning" to running,
        "granted" to granted,
        "uid" to uid,
        "reason" to reason,
    )

    companion object {
        private const val TAG = "ShizukuBridge"
        private const val PERMISSION_REQUEST_CODE = 2411
        private const val UNKNOWN_UID = -1L
        private const val SHIZUKU_PACKAGE = "moe.shizuku.privileged.api"

        const val CHANNEL_NAME = "org.supass.ai_su_pass/shizuku"
        const val REASON_NOT_INSTALLED = "notInstalled"
        const val REASON_NOT_GRANTED = "notGranted"
    }
}
