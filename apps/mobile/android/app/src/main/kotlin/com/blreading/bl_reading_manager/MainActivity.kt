package com.blreading.bl_reading_manager

import android.content.Intent
import java.io.ByteArrayOutputStream
import android.webkit.WebView
import android.view.ViewGroup
import android.view.View
import android.os.SystemClock
import android.media.session.PlaybackState
import android.media.session.MediaSessionManager
import android.media.MediaMetadata
import android.graphics.Bitmap
import android.content.ComponentName
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.KeyEvent
import android.view.WindowManager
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

    /** Màn đọc đang mở: giữ sáng màn hình và dùng nút âm lượng để cuộn. */
    private var reading = false
    private var readerChannel: MethodChannel? = null

    private fun quietWebViews(view: View) {
        if (view is WebView) {
            view.isHapticFeedbackEnabled = false
            view.setOnLongClickListener { true }
        } else if (view is ViewGroup) {
            for (i in 0 until view.childCount) quietWebViews(view.getChildAt(i))
        }
    }

    private fun nowPlaying(): Map<String, Any?>? {
        val manager = getSystemService(MEDIA_SESSION_SERVICE) as MediaSessionManager
        val sessions = try {
            manager.getActiveSessions(ComponentName(this, MediaListener::class.java))
        } catch (e: SecurityException) {
            return mapOf("denied" to true)
        }
        val music = sessions.filter {
            it.packageName == "com.spotify.music" ||
                it.packageName == "com.google.android.apps.youtube.music"
        }
        val player = music.firstOrNull { it.playbackState?.state == PlaybackState.STATE_PLAYING }
            ?: music.firstOrNull() ?: return null
        val meta = player.metadata ?: return null
        val state = player.playbackState
        var position = state?.position ?: 0L
        if (state?.state == PlaybackState.STATE_PLAYING) {
            position += ((SystemClock.elapsedRealtime() - state.lastPositionUpdateTime) *
                state.playbackSpeed).toLong()
        }
        val queue = player.queue
        val index = queue?.indexOfFirst { it.queueId == state?.activeQueueItemId } ?: -1
        val next = if (index >= 0) queue?.getOrNull(index + 1)?.description?.title?.toString() else null
        val art = (meta.getBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART)
            ?: meta.getBitmap(MediaMetadata.METADATA_KEY_ART))?.let { bitmap ->
            val out = ByteArrayOutputStream()
            Bitmap.createScaledBitmap(bitmap, 128, 128, true)
                .compress(Bitmap.CompressFormat.PNG, 100, out)
            out.toByteArray()
        }
        return mapOf(
            "title" to meta.getString(MediaMetadata.METADATA_KEY_TITLE),
            "artist" to meta.getString(MediaMetadata.METADATA_KEY_ARTIST),
            "duration" to meta.getLong(MediaMetadata.METADATA_KEY_DURATION),
            "position" to position,
            "next" to next,
            "art" to art
        )
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val code = event.keyCode
        if (reading && (code == KeyEvent.KEYCODE_VOLUME_UP || code == KeyEvent.KEYCODE_VOLUME_DOWN)) {
            if (event.action == KeyEvent.ACTION_DOWN) {
                readerChannel?.invokeMethod("volume", code == KeyEvent.KEYCODE_VOLUME_DOWN)
            }
            return true // không đổi âm lượng khi đang đọc
        }
        return super.dispatchKeyEvent(event)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "readscape/widget")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeResume" -> {
                        val resume = intent?.getBooleanExtra("resume", false) == true
                        intent?.removeExtra("resume")
                        result.success(resume)
                    }
                    "setStory" -> {
                        ResumeWidget.save(this, call.arguments as? String ?: "")
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Điều khiển nhạc đang phát ở app khác (Spotify, YouTube Music...).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "readscape/music")
            .setMethodCallHandler { call, result ->
                val audio = getSystemService(AUDIO_SERVICE) as AudioManager
                when (call.method) {
                    "open" -> {
                        val app = packageManager.getLaunchIntentForPackage(call.arguments as String)
                        if (app != null) startActivity(app)
                        result.success(app != null)
                    }
                    "key" -> {
                        val code = call.arguments as Int
                        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, code))
                        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, code))
                        result.success(null)
                    }
                    "volume" -> {
                        audio.adjustStreamVolume(
                            AudioManager.STREAM_MUSIC,
                            if (call.arguments as Boolean) AudioManager.ADJUST_RAISE
                            else AudioManager.ADJUST_LOWER,
                            AudioManager.FLAG_SHOW_UI
                        )
                        result.success(null)
                    }
                    "now" -> result.success(nowPlaying())
                    "access" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    "quiet" -> {
                        quietWebViews(window.decorView)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        readerChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "readscape/reader")
        readerChannel?.setMethodCallHandler { call, result ->
            if (call.method == "setReading") {
                reading = call.arguments as? Boolean ?: false
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (reading) window.addFlags(flag) else window.clearFlags(flag)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }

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