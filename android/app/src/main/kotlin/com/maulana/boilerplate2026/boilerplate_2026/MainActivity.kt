package com.maulana.boilerplate2026.boilerplates

import android.app.AppOpsManager
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.util.Log
import android.view.WindowManager
import androidx.activity.enableEdgeToEdge
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.system.exitProcess

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val SECURITY_CHANNEL = "com.boilerplate.security/channel"

        init {
            // Memuat library native security_check hanya pada mode rilis/non-debug
            if (!BuildConfig.DEBUG) {
                try {
                    System.loadLibrary("security_check")
                } catch (e: Throwable) {
                    e.printStackTrace()
                }
            }
        }
    }

    // Deklarasi antarmuka fungsi native C++
    external fun isSecurityCompromised(): Boolean
    external fun killProcessNative()
    external fun securityChallenge(nonce: String, timestamp: Long): String

    /// Mendapatkan daftar aplikasi yang memiliki izin MOCK_LOCATION aktif di perangkat.
    /// Menggunakan AppOpsManager untuk memeriksa status operasi MOCK_LOCATION
    /// pada setiap aplikasi yang terinstal (kecuali aplikasi sistem).
    private fun getMockLocationApps(): List<Map<String, String>> {
        val result = mutableListOf<Map<String, String>>()
        try {
            val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager
                ?: return result

            val packages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getInstalledPackages(PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getInstalledPackages(0)
            }

            for (pkg in packages) {
                try {
                    val appInfo = pkg.applicationInfo ?: continue

                    // Lewati aplikasi sistem kecuali yang telah dimodifikasi
                    val isSystemApp = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
                    val isUpdatedSystemApp = (appInfo.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0
                    if (isSystemApp && !isUpdatedSystemApp) continue

                    @Suppress("DEPRECATION")
                    val mode = appOps.checkOpNoThrow(
                        AppOpsManager.OPSTR_MOCK_LOCATION,
                        appInfo.uid,
                        pkg.packageName
                    )

                    if (mode == AppOpsManager.MODE_ALLOWED) {
                        val appLabel = try {
                            packageManager.getApplicationLabel(appInfo).toString()
                        } catch (_: Exception) {
                            pkg.packageName
                        }

                        result.add(
                            mapOf(
                                "packageName" to pkg.packageName,
                                "appName" to appLabel
                            )
                        )
                    }
                } catch (_: Exception) {
                    // Lewati package yang error
                }
            }
        } catch (e: Exception) {
            Log.e("MainActivity", "Error getMockLocationApps: ${e.message}")
        }
        return result
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkNativeSecurity" -> {
                    try {
                        val compromised = if (!BuildConfig.DEBUG) isSecurityCompromised() else false
                        result.success(compromised)
                    } catch (e: Throwable) {
                        result.success(false)
                    }
                }
                "killProcess" -> {
                    try {
                        if (!BuildConfig.DEBUG) {
                            killProcessNative()
                        }
                    } catch (_: Throwable) {}
                    Process.killProcess(Process.myPid())
                    exitProcess(1)
                }
                "securityChallenge" -> {
                    try {
                        val nonce = call.argument<String>("nonce") ?: ""
                        val timestamp = (call.argument<Number>("timestamp"))?.toLong() ?: 0L
                        val response = if (!BuildConfig.DEBUG) {
                            securityChallenge(nonce, timestamp)
                        } else {
                            "debug_challenge_response"
                        }
                        result.success(response)
                    } catch (e: Throwable) {
                        result.error("CHALLENGE_FAILED", e.message, null)
                    }
                }
                "setSecureMode" -> {
                    try {
                        val enable = call.argument<Boolean>("enabled") ?: call.argument<Boolean>("enable") ?: false
                        // Hanya terapkan proteksi FLAG_SECURE pada mode rilis
                        if (!BuildConfig.DEBUG) {
                            if (enable) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                        }
                        result.success(true)
                    } catch (e: Throwable) {
                        result.error("SECURE_MODE_ERROR", e.message, null)
                    }
                }
                "getMockLocationApps" -> {
                    try {
                        val apps = getMockLocationApps()
                        result.success(apps)
                    } catch (e: Throwable) {
                        result.error("MOCK_LOCATION_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}