package com.blreading.bl_reading_manager

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL = "bl_reading_manager/overlay"

        /** Used by the bubble service to send button presses back to Dart. */
        @JvmStatic
        var overlayMethodChannel: MethodChannel? = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        overlayMethodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                // Doubles as "update": the service applies the new state to a
                // bubble that's already showing.
                "showOverlay" -> {
                    showOverlay(call)
                    result.success(true)
                }
                "hideOverlay" -> {
                    stopService(Intent(this, QuickReadOverlayService::class.java))
                    result.success(true)
                }
                "isShowing" -> result.success(QuickReadOverlayService.isRunning)
                "hasPermission" -> result.success(canDrawOverlays())
                "requestPermission" -> {
                    requestOverlayPermission()
                    result.success(canDrawOverlays())
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        overlayMethodChannel?.setMethodCallHandler(null)
        overlayMethodChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun canDrawOverlays(): Boolean {
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)
    }

    private fun requestOverlayPermission() {
        if (canDrawOverlays()) return
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:$packageName")
        )
        startActivity(intent)
    }

    private fun showOverlay(call: MethodCall) {
        if (!canDrawOverlays()) {
            requestOverlayPermission()
            return
        }
        val intent = Intent(this, QuickReadOverlayService::class.java).apply {
            putExtra("title", call.argument<String>("title") ?: "Đang đọc")
            putExtra("chapter", call.argument<Int>("chapter") ?: 0)
            putExtra("status", call.argument<String>("status") ?: "Đang đọc")
            putExtra("elapsedSeconds", call.argument<Number>("elapsedSeconds")?.toLong() ?: 0L)
            putExtra("running", call.argument<Boolean>("running") ?: false)
        }
        // First start must be a foreground-service start. Later updates go
        // through plain startService, which is allowed even while the app is
        // in the background (e.g. you're in Chrome) because the service is
        // already running.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !QuickReadOverlayService.isRunning) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }
}