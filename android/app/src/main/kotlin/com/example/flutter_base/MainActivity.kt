package com.ssm.captain

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Same contract as iOS AppDelegate: Dart shows a placeholder instead
        // of the map when no Google Maps key was injected.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ssm_driver/maps")
            .setMethodCallHandler { call, result ->
                if (call.method == "isConfigured") {
                    result.success(hasMapsKey())
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun hasMapsKey(): Boolean = try {
        val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.getApplicationInfo(
                packageName,
                PackageManager.ApplicationInfoFlags.of(PackageManager.GET_META_DATA.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
        }
        !info.metaData?.getString("com.google.android.geo.API_KEY").isNullOrBlank()
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }
}
