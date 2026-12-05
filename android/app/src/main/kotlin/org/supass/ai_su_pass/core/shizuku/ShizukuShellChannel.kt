package org.supass.ai_su_pass.core.shizuku

import android.content.pm.PackageManager
import android.os.SystemClock
import android.util.Log
import org.supass.ai_su_pass.core.shell.ShellChannel
import org.supass.ai_su_pass.core.shell.ShellProtocol
import org.supass.ai_su_pass.core.shell.ShellResult
import org.supass.ai_su_pass.core.shell.ShellStatus
import rikka.shizuku.Shizuku
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * 由 Shizuku 提供 shell 身份的命令通道。
 *
 * 用户只要在 Shizuku 里给本应用授权，这里就能以 uid=2000 跑 `/system/bin/sh -c`，
 * 不需要无线调试配对码。与 [org.supass.ai_su_pass.core.adb.AdbShellChannel] 一样
 * 实现 [ShellChannel]，因此 GhostKey / GhostLock 这些原生侧会话可以透明换通道。
 *
 * 一次性命令仍走 raw 语义：stdout 与 stderr 分开、退出码来自进程本身，
 * 绝不把 stderr 并进 stdout——提权链路要靠 stdout 的文本做判定。
 */
internal class ShizukuShellChannel : ShellChannel {

    override val source: String get() = SOURCE

    @Volatile
    private var identity: Long = UNKNOWN_UID

    /** stdout / stderr 必须同时消费，否则任一路填满缓冲都会把进程卡死。 */
    private val readers = Executors.newFixedThreadPool(2) { runnable ->
        Thread(runnable, "shizuku-shell-reader").apply { isDaemon = true }
    }

    /** 只读 binder 与权限位，不执行命令、不拉起服务。 */
    override fun status(): ShellStatus {
        val ready = runCatching {
            Shizuku.pingBinder() &&
                Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
        identity = if (ready) {
            runCatching { Shizuku.getUid().toLong() }.getOrDefault(UNKNOWN_UID)
        } else {
            UNKNOWN_UID
        }
        return if (ready && identity > 0L) ShellStatus.READY else ShellStatus.NOT_CONNECTED
    }

    override val uid: Long get() = identity

    override fun exec(
        command: String,
        timeoutMs: Long,
        stdin: ByteArray?,
    ): ShellResult {
        val startedAt = SystemClock.elapsedRealtime()
        if (status() != ShellStatus.READY) {
            return unstarted("shizukuNotReady", startedAt)
        }

        val process = runCatching {
            Shizuku.newProcess(arrayOf("sh", "-c", command), null, null)
        }.getOrElse { throwable ->
            Log.w(TAG, "newProcess failed: ${throwable.javaClass.simpleName}")
            return unstarted("shizukuProcessFailed", startedAt)
        }

        val stdoutTask = readers.submit(Callable {
            process.inputStream.use { input -> input.readBytes() }
        })
        val stderrTask = readers.submit(Callable {
            process.errorStream.use { input -> input.readBytes() }
        })

        // 不读 stdin 的命令要立刻拿到 EOF，否则会一直挂在 read() 上到超时。
        runCatching {
            process.outputStream.use { output ->
                if (stdin != null && stdin.isNotEmpty()) {
                    output.write(stdin)
                    output.flush()
                }
            }
        }

        val unbounded = timeoutMs <= 0L
        val finished = runCatching {
            if (unbounded) {
                process.waitFor()
                true
            } else {
                process.waitForTimeout(timeoutMs, TimeUnit.MILLISECONDS)
            }
        }.getOrDefault(false)

        val timedOut = !finished
        if (timedOut) {
            runCatching { process.destroy() }
            runCatching { process.waitForTimeout(TERMINATE_GRACE_MS, TimeUnit.MILLISECONDS) }
        }

        val stdout = runCatching { stdoutTask.get(REPLY_GRACE_MS, TimeUnit.MILLISECONDS) }
            .getOrDefault(ByteArray(0))
        val stderr = runCatching { stderrTask.get(REPLY_GRACE_MS, TimeUnit.MILLISECONDS) }
            .getOrDefault(ByteArray(0))
        val exitCode = if (finished) {
            runCatching { process.exitValue() }.getOrDefault(ShellProtocol.EXIT_NOT_STARTED)
        } else {
            ShellProtocol.EXIT_NOT_STARTED
        }

        return ShellResult(
            exitCode = exitCode,
            stdout = String(stdout, Charsets.UTF_8),
            stderr = String(stderr, Charsets.UTF_8),
            durationMs = SystemClock.elapsedRealtime() - startedAt,
            timedOut = timedOut,
        )
    }

    fun dispose() {
        readers.shutdownNow()
    }

    private fun unstarted(reason: String, startedAt: Long) = ShellResult(
        exitCode = ShellProtocol.EXIT_NOT_STARTED,
        stdout = "",
        stderr = reason,
        durationMs = SystemClock.elapsedRealtime() - startedAt,
        timedOut = false,
    )

    companion object {
        private const val TAG = "ShizukuShellChannel"
        const val SOURCE = "shizuku"
        private const val UNKNOWN_UID = -1L
        private const val TERMINATE_GRACE_MS = 500L
        private const val REPLY_GRACE_MS = 2000L
    }
}
