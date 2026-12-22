package com.simulator.social_simulator

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Debug
import android.os.PowerManager
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.Locale
import java.util.TimeZone
import kotlin.concurrent.thread
import kotlin.system.exitProcess

// local_auth 生物识别需要 FragmentActivity（系统指纹/面容弹窗基于 Fragment）
class MainActivity : FlutterFragmentActivity() {
    private val ICON_CHANNEL = "app_icon"
    private val LICENSE_CHANNEL = "license"
    private val PAY_NOTIFY_CHANNEL = "pay_notify"
    private val PAY_NOTIFY_ID = "sai-payment-sound"
    private val PAY_NOTIFY_NOTI_ID = 341553579
    private var payWakeLock: PowerManager.WakeLock? = null
    private var payNotifyChannelReady = false
    private var payNotifyLargeIcon: android.graphics.Bitmap? = null

    private val aliases = listOf(
        "AliasDefault",
        "AliasWechat",
        "AliasAlipayBlack",
        "AliasAlipayBlue",
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 主动反调试：轮询 /proc/self/status 的 TracerPid，发现调试器附着即自杀
        // （仅 release 包生效；debug 包不启用，避免影响开发调试）
        if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) == 0) {
            startAntiDebugWatch()
        }

        // 换桌面图标通道
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ICON_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "set" -> {
                        val index = call.argument<Int>("index") ?: 0
                        setLauncherIcon(index)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        // 模拟收款声音：到账通知（对标原版 channel=sai-payment-sound，标题/正文由 Dart 传入）
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PAY_NOTIFY_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "prepare" -> {
                            // 预创建通知通道并缓存大图标，播报时直接 notify，避免首次下发延迟
                            ensurePayNotifyReady()
                            result.success(true)
                        }
                        "notify" -> {
                            val title = call.argument<String>("title") ?: "微信"
                            val text = call.argument<String>("text") ?: ""
                            postPayNotify(title, text)
                            result.success(true)
                        }
                        "cancel" -> {
                            val nm = getSystemService(NotificationManager::class.java)
                            nm.cancel(PAY_NOTIFY_NOTI_ID)
                            result.success(true)
                        }
                        "keepAwake" -> {
                            acquirePayWakeLock()
                            result.success(true)
                        }
                        "releaseAwake" -> {
                            releasePayWakeLock()
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (t: Throwable) {
                    Log.w("PayNotify", "channel error: ${t.message}")
                    result.success(false)
                }
            }

        // 授权通道：设备 ID / 指纹原料 / 签名哈希 / 环境风险
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LICENSE_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "getDeviceId" -> {
                            // 安卓：ANDROID_ID（64 位 hex，设备唯一，恢复出厂会变）
                            val id = Settings.Secure.getString(
                                contentResolver, Settings.Secure.ANDROID_ID)
                                ?: ""
                            result.success(id)
                        }
                        "getFingerprintParts" -> result.success(buildFingerprintParts())
                        "getSignatureHash" -> result.success(signatureSha256())
                        "getEnvRisks" -> result.success(detectEnvRisks())
                        "preventScreenCapture" -> result.success(null)
                        else -> result.notImplemented()
                    }
                } catch (t: Throwable) {
                    Log.w("License", "channel error ${call.method}: ${t.message}")
                    result.success(null)
                }
            }
    }

    // ---------- 模拟收款到账通知 ----------
    private fun ensurePayNotifyReady() {
        if (!payNotifyChannelReady) {
            val nm = getSystemService(NotificationManager::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                var ch = nm.getNotificationChannel(PAY_NOTIFY_ID)
                if (ch == null) {
                    ch = NotificationChannel(
                        PAY_NOTIFY_ID, "模拟收款通知", NotificationManager.IMPORTANCE_HIGH
                    )
                    ch.description = "收款到账语音播报通知"
                    ch.enableVibration(true)
                    ch.enableLights(true)
                    nm.createNotificationChannel(ch)
                }
            }
            payNotifyLargeIcon =
                android.graphics.BitmapFactory.decodeResource(resources, R.drawable.ic_stat_notify_large)
            payNotifyChannelReady = true
        }
    }

    private fun postPayNotify(title: String, text: String) {
        ensurePayNotifyReady()
        val nm = getSystemService(NotificationManager::class.java)
        val launch = (packageManager.getLaunchIntentForPackage(packageName)
            ?: Intent(this, MainActivity::class.java)).apply {
            addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        val pi = PendingIntent.getActivity(
            this, 0, launch,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        // 幻图到账通知图标：小图标为白色「幻」字形单色剪影（状态栏自动着色，无黑色圆底），
        // 大图标为幻图应用图标（不再使用星图星空「星」图标）
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, PAY_NOTIFY_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        builder.setSmallIcon(R.drawable.ic_stat_pay)
            .setLargeIcon(payNotifyLargeIcon)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_MESSAGE)
            .setContentIntent(pi)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            @Suppress("DEPRECATION")
            builder.setPriority(Notification.PRIORITY_HIGH).setDefaults(Notification.DEFAULT_ALL)
        }
        nm.notify(PAY_NOTIFY_NOTI_ID, builder.build())
    }

    // ---------- 循环播报息屏保活（CPU 不休眠，Dart 定时/语音继续运行） ----------
    @Suppress("WakelockTimeout")
    private fun acquirePayWakeLock() {
        try {
            if (payWakeLock == null) {
                val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                payWakeLock = pm.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK, "huantu:pay_loop"
                ).apply { setReferenceCounted(false) }
            }
            if (payWakeLock?.isHeld != true) payWakeLock?.acquire()
        } catch (t: Throwable) {
            Log.w("PayNotify", "wakeLock acquire error: ${t.message}")
        }
    }

    private fun releasePayWakeLock() {
        try {
            if (payWakeLock?.isHeld == true) payWakeLock?.release()
        } catch (t: Throwable) {
            Log.w("PayNotify", "wakeLock release error: ${t.message}")
        }
    }

    override fun onDestroy() {
        releasePayWakeLock()
        super.onDestroy()
    }

    // ---------- 复合指纹原料（哈希在 Dart 端完成） ----------
    private fun buildFingerprintParts(): Map<String, String> {
        val dm = resources.displayMetrics
        val parts = LinkedHashMap<String, String>()
        parts["brand"] = Build.BRAND ?: ""
        parts["manufacturer"] = Build.MANUFACTURER ?: ""
        parts["model"] = Build.MODEL ?: ""
        parts["device"] = Build.DEVICE ?: ""
        parts["product"] = Build.PRODUCT ?: ""
        parts["board"] = Build.BOARD ?: ""
        parts["hardware"] = Build.HARDWARE ?: ""
        parts["fingerprint"] = Build.FINGERPRINT ?: ""
        parts["display"] = Build.DISPLAY ?: ""
        parts["host"] = Build.HOST ?: ""
        parts["release"] = Build.VERSION.RELEASE ?: ""
        parts["sdk"] = Build.VERSION.SDK_INT.toString()
        parts["cpu"] = Build.SUPPORTED_ABIS?.firstOrNull() ?: ""
        parts["screen"] = "${dm.widthPixels}x${dm.heightPixels}"
        parts["density"] = dm.densityDpi.toString()
        parts["android_id"] = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID) ?: ""
        parts["timezone"] = TimeZone.getDefault().id
        parts["locale"] = Locale.getDefault().toString()
        return parts
    }

    // ---------- 包签名 SHA256（完整性校验：二次打包/签名篡改检测） ----------
    private fun signatureSha256(): String? {
        return try {
            val pm = packageManager
            val info = if (Build.VERSION.SDK_INT >= 28) {
                pm.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
            }
            val sigs = if (Build.VERSION.SDK_INT >= 28) {
                info.signingInfo?.apkContentsSigners
            } else {
                @Suppress("DEPRECATION")
                info.signatures
            }
            val cert = sigs?.firstOrNull()?.toByteArray() ?: return null
            MessageDigest.getInstance("SHA-256").digest(cert)
                .joinToString("") { "%02x".format(it) }
        } catch (t: Throwable) {
            Log.w("License", "sig error: ${t.message}")
            null
        }
    }

    // ---------- 运行时环境风险检测 ----------
    private fun detectEnvRisks(): List<String> {
        val risks = mutableListOf<String>()
        try {
            val fp = (Build.FINGERPRINT ?: "").lowercase()
            val model = (Build.MODEL ?: "").lowercase()
            val product = (Build.PRODUCT ?: "").lowercase()
            val manu = (Build.MANUFACTURER ?: "").lowercase()
            val device = (Build.DEVICE ?: "").lowercase()

            // 模拟器 / 虚拟机
            if (fp.contains("generic") || fp.contains("vbox") || fp.contains("goldfish") ||
                fp.contains("ranchu") || fp.contains("test-keys") ||
                product.contains("sdk_gphone") || product.contains("vbox") ||
                product.contains("emulator") || product.contains("google_sdk") ||
                model.contains("emulator") || model.contains("google_sdk") || model.contains("sdk_gphone") ||
                manu.contains("genymotion") || device.contains("generic") || device.contains("vbox")
            ) risks.add("emulator")

            // 云手机
            if (fp.contains("vphone") || product.contains("vphone") || product.contains("cloudphone") ||
                device.contains("vphone")
            ) risks.add("cloud_phone")
            for (pkg in listOf(
                "com.redfinger.client", "com.baberitz.cloudphone", "cn.redfinger",
            )) {
                if (hasPackage(pkg)) { risks.add("cloud_phone"); break }
            }

            // Root / 越狱
            if (anyFileExists("/system/bin/su", "/system/xbin/su", "/sbin/su", "/system/sd/xbin/su",
                    "/vendor/bin/su", "/su/bin/su", "/data/adb/magisk", "/sbin/.magisk") ||
                (Build.TAGS ?: "").contains("test-keys")
            ) risks.add("root")

            // Xposed 注入
            if (anyFileExists("/system/framework/XposedBridge.jar", "/system/lib/libxposed_art.so",
                    "/system/lib64/libxposed_art.so")
            ) risks.add("xposed")

            // Frida 注入：默认端口 27042/27043 监听 + 落地文件
            if (portListening(0x69A2) || portListening(0x69A3) ||
                anyFileExists("/data/local/tmp/frida-server", "/data/local/tmp/frida-agent.so",
                    "/data/local/tmp/re.frida.server")
            ) risks.add("frida")

            // 系统代理（抓包环境）
            val proxyHost = System.getProperty("http.proxyHost")
            val proxyHosts = System.getProperty("https.proxyHost")
            if (!proxyHost.isNullOrBlank() || !proxyHosts.isNullOrBlank()) risks.add("proxy")

            // 应用分身 / 多开
            for (pkg in listOf(
                "com.lbe.parallel.intl", "com.lbe.parallel", "com.excelliance.multiaccount",
                "com.excelliance.dualaid", "com.qihoo.magic", "com.duokan.phone.remotecontroller",
            )) {
                if (pkg != packageName && hasPackage(pkg)) { risks.add("clone"); break }
            }

            // 虚拟定位
            if (try {
                    Settings.Secure.getInt(contentResolver, Settings.Secure.ALLOW_MOCK_LOCATION, 0) == 1
                } catch (t: Throwable) { false }
            ) risks.add("gps")
            for (pkg in listOf(
                "com.lexa.fakegps", "com.theappninjas.fakegpsjoystick", "com.incorporateapps.fakegps_fre",
            )) {
                if (hasPackage(pkg)) { risks.add("gps"); break }
            }

            // 调试器attach
            if (Debug.isDebuggerConnected() || Debug.waitingForDebugger()) risks.add("debugger")
        } catch (t: Throwable) {
            Log.w("License", "env error: ${t.message}")
        }
        return risks
    }

    private fun hasPackage(pkg: String): Boolean = try {
        packageManager.getPackageInfo(pkg, 0)
        true
    } catch (t: Throwable) {
        false
    }

    private fun anyFileExists(vararg paths: String): Boolean {
        for (p in paths) {
            try { if (File(p).exists()) return true } catch (t: Throwable) { /* SELinux 拒绝忽略 */ }
        }
        return false
    }

    /** 从 /proc/net/tcp（含 tcp6）解析端口是否处于监听，无阻塞 */
    private fun portListening(portHex: Int): Boolean {
        val target = String.format("%04X", portHex)
        for (f in listOf("/proc/net/tcp", "/proc/net/tcp6")) {
            try {
                val lines = File(f).readLines()
                for (i in 1 until lines.size) {
                    val cols = lines[i].trim().split(Regex("\\s+"))
                    if (cols.size > 3 && cols[1].uppercase().endsWith(":$target") && cols[3] == "0A") return true
                }
            } catch (t: Throwable) { /* 读取失败忽略 */ }
        }
        return false
    }

    // 主动反调试守护线程：每 3 秒读一次 TracerPid（ptrace 附着的调试器 PID）
    private fun startAntiDebugWatch() {
        thread(isDaemon = true, name = "ad-watch") {
            val pid = android.os.Process.myPid()
            while (true) {
                try {
                    File("/proc/self/status").useLines { lines ->
                        for (line in lines) {
                            if (line.startsWith("TracerPid:")) {
                                val tracer = line.substringAfter(':').trim().toIntOrNull() ?: 0
                                if (tracer != 0) {
                                    android.os.Process.killProcess(pid)
                                    exitProcess(1)
                                }
                                break
                            }
                        }
                    }
                } catch (_: Throwable) {
                    // 读失败不处理，下轮重试
                }
                Thread.sleep(3000)
            }
        }
    }

    private fun setLauncherIcon(index: Int) {
        val target = aliases.getOrElse(index) { aliases.first() }
        for (alias in aliases) {
            val state = if (alias == target) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            packageManager.setComponentEnabledSetting(
                ComponentName(this, "$packageName.$alias"),
                state,
                PackageManager.DONT_KILL_APP,
            )
        }
    }
}
