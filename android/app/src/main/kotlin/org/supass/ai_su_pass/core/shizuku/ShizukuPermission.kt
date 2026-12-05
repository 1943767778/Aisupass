package org.supass.ai_su_pass.core.shizuku

import android.content.pm.PackageManager
import rikka.shizuku.Shizuku

/**
 * Shizuku 授权状态的实时探测。
 *
 * Shizuku SDK 13.1.0 把授权结果缓存在静态字段 `permissionGranted` 里：
 * 一旦授过权，`checkSelfPermission()` 会直接返回缓存值，即使后来用户在
 * Shizuku 里撤销了授权也一样。刷新卡片因此会一直显示「已授权」。
 *
 * 这里在每次探测前清掉该缓存，强制 SDK 走 `IShizukuService.checkSelfPermission`
 * 向 Shizuku 服务查询真实状态；反射失败时退回 SDK 默认行为，不影响可用性。
 */
internal object ShizukuPermission {

    /** 实时读取本应用是否仍被 Shizuku 授权。 */
    fun isGranted(): Boolean {
        resetSdkCache()
        return runCatching {
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
        }.getOrDefault(false)
    }

    private fun resetSdkCache() {
        runCatching {
            val field = Shizuku::class.java.getDeclaredField("permissionGranted")
            field.isAccessible = true
            field.setBoolean(null, false)
        }
    }
}
