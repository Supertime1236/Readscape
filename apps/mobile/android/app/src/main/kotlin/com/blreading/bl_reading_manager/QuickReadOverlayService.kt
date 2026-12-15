package com.blreading.bl_reading_manager

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import android.widget.Toast
import java.util.Locale

/**
 * The floating reading bubble.
 *
 * Runs as a foreground service so Android keeps the process (and therefore
 * the Dart side that owns the real reading clock) alive while you're in
 * Chrome. The bubble ticks its OWN clock once a second from the last
 * (elapsedSeconds, running) pair Dart sent, so it shows live time without
 * Dart pushing an update every second. Dart only pushes when something
 * actually changes: story, chapter, status, or start/pause.
 */
class QuickReadOverlayService : Service() {

    companion object {
        const val ACTION_STOP = "com.blreading.bl_reading_manager.OVERLAY_STOP"
        private const val CHANNEL_ID = "reading_bubble"
        private const val NOTIFICATION_ID = 4242
        private const val AUTO_COLLAPSE_MS = 6000L

        @Volatile
        var isRunning: Boolean = false
            private set
    }

    private lateinit var windowManager: WindowManager
    private val handler = Handler(Looper.getMainLooper())

    private var rootView: LinearLayout? = null
    private var params: WindowManager.LayoutParams? = null

    private var collapsedPill: LinearLayout? = null
    private var collapsedDot: View? = null
    private var collapsedTimer: TextView? = null

    private var expandedCard: LinearLayout? = null
    private var titleText: TextView? = null
    private var metaText: TextView? = null
    private var timerText: TextView? = null
    private var toggleButton: TextView? = null

    private var title = "Chưa chọn truyện"
    private var chapter = 0
    private var status = "Đang đọc"
    private var baseSeconds = 0L
    private var baseAtMs = 0L
    private var running = false
    private var expanded = false

    private var touchSlop = 0

    private val ticker = object : Runnable {
        override fun run() {
            refreshTimer()
            if (running) handler.postDelayed(this, 1000)
        }
    }

    private val autoCollapse = Runnable {
        if (expanded) setExpanded(false)
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        touchSlop = ViewConfiguration.get(this).scaledTouchSlop
        isRunning = true
        ensureForeground()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Must be (re)asserted on every start so a repeated
        // startForegroundService() call never trips the 5-second rule.
        ensureForeground()

        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }

        if (intent != null) applyState(intent)

        if (rootView == null) {
            try {
                createOverlay()
            } catch (e: Exception) {
                Toast.makeText(
                    this,
                    "Không hiện được bong bóng. Hãy kiểm tra quyền \"Hiển thị trên các ứng dụng khác\".",
                    Toast.LENGTH_LONG
                ).show()
                stopSelf()
                return START_NOT_STICKY
            }
        }
        refreshAll()
        // NOT sticky on purpose: if the system kills us, coming back with
        // blank state would be worse than just staying closed.
        return START_NOT_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // The app was swiped away: the Dart side (the real clock) is gone,
        // so a lingering bubble would only show stale data. Close it.
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        removeOverlayView()
        isRunning = false
        notifyDartClosed()
        super.onDestroy()
    }

    // ---------------------------------------------------------------- state

    private fun applyState(intent: Intent) {
        title = intent.getStringExtra("title") ?: title
        chapter = intent.getIntExtra("chapter", chapter)
        status = intent.getStringExtra("status") ?: status
        baseSeconds = intent.getLongExtra("elapsedSeconds", elapsedSeconds())
        baseAtMs = SystemClock.elapsedRealtime()
        running = intent.getBooleanExtra("running", running)
    }

    private fun elapsedSeconds(): Long {
        if (!running) return baseSeconds
        return baseSeconds + (SystemClock.elapsedRealtime() - baseAtMs) / 1000
    }

    private fun formatTime(totalSeconds: Long): String {
        val s = if (totalSeconds < 0) 0L else totalSeconds
        val h = s / 3600
        val m = (s % 3600) / 60
        val sec = s % 60
        return if (h > 0) {
            String.format(Locale.US, "%d:%02d:%02d", h, m, sec)
        } else {
            String.format(Locale.US, "%02d:%02d", m, sec)
        }
    }

    // ------------------------------------------------------- foreground svc

    private fun ensureForeground() {
        try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= 34) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            // If the OS refuses, the bubble still shows for as long as the
            // process lives; it just isn't protected from being killed.
        }
    }

    private fun buildNotification(): Notification {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Bong bóng đọc truyện",
                    NotificationManager.IMPORTANCE_MIN
                )
                channel.setShowBadge(false)
                nm.createNotificationChannel(channel)
            }
        }

        val stopIntent = Intent(this, QuickReadOverlayService::class.java).apply {
            action = ACTION_STOP
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
        val stopPending = PendingIntent.getService(this, 1, stopIntent, flags)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            Notification.Builder(this)
        }
        builder
            .setSmallIcon(applicationInfo.icon)
            .setContentTitle("Bong bóng đọc truyện đang bật")
            .setContentText("Bấm \"Tắt\" để đóng bong bóng")
            .setOngoing(true)
            .setShowWhen(false)
            .addAction(0, "Tắt", stopPending)
        return builder.build()
    }

    // -------------------------------------------------------------- overlay

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    private fun rounded(fill: Int, radiusPx: Int, stroke: Int? = null): GradientDrawable {
        return GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = radiusPx.toFloat()
            setColor(fill)
            if (stroke != null) setStroke(dp(1), stroke)
        }
    }

    private fun oval(fill: Int): GradientDrawable {
        return GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(fill)
        }
    }

    private fun chip(label: String, bg: String, fg: String, onClick: () -> Unit): TextView {
        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor(fg))
            textSize = 13f
            setTypeface(typeface, Typeface.BOLD)
            background = rounded(Color.parseColor(bg), dp(12))
            setPadding(dp(8), dp(10), dp(8), dp(10))
            isClickable = true
            setOnClickListener { onClick() }
        }
    }

    private fun row(vararg children: View): LinearLayout {
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        children.forEachIndexed { index, child ->
            val lp = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            if (index > 0) lp.leftMargin = dp(8)
            container.addView(child, lp)
        }
        return container
    }

    private fun createOverlay() {
        val surface = Color.parseColor("#F2201C26")
        val outline = Color.parseColor("#55FFFFFF")

        // ---- collapsed pill: status dot + live timer
        val dot = View(this)
        val pillTimer = TextView(this).apply {
            setTextColor(Color.WHITE)
            textSize = 15f
            setTypeface(Typeface.MONOSPACE, Typeface.BOLD)
        }
        val pill = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(12), dp(8), dp(14), dp(8))
            background = rounded(surface, dp(22), outline)
            addView(dot, LinearLayout.LayoutParams(dp(10), dp(10)).apply { rightMargin = dp(8) })
            addView(pillTimer)
        }

        // ---- expanded card: title, chapter, big timer, controls
        val titleView = TextView(this).apply {
            setTextColor(Color.WHITE)
            textSize = 15f
            setTypeface(typeface, Typeface.BOLD)
            maxLines = 1
            ellipsize = android.text.TextUtils.TruncateAt.END
            maxWidth = dp(220)
        }
        val metaView = TextView(this).apply {
            setTextColor(Color.parseColor("#CBBFD3"))
            textSize = 12f
        }
        val bigTimer = TextView(this).apply {
            setTextColor(Color.parseColor("#F5B8E6"))
            textSize = 30f
            setTypeface(Typeface.MONOSPACE, Typeface.BOLD)
        }

        val minus = chip("−1", "#33FFFFFF", "#FFFFFF") { bumpChapter(-1) }
        val toggle = chip("▶ Đọc", "#F5B8E6", "#3B1B35") { toggleTimer() }
        val plus = chip("+1", "#33FFFFFF", "#FFFFFF") { bumpChapter(1) }
        val openChip = chip("Mở app", "#22FFFFFF", "#FFFFFF") { openApp() }
        val closeChip = chip("Đóng", "#22FFFFFF", "#FFB4AB") { stopSelf() }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(14), dp(12), dp(14), dp(12))
            minimumWidth = dp(240)
            background = rounded(surface, dp(20), outline)
            addView(titleView)
            addView(metaView)
            addView(bigTimer, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(4); bottomMargin = dp(8) })
            addView(row(minus, toggle, plus))
            addView(row(openChip, closeChip), LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = dp(8) })
            visibility = View.GONE
        }

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            addView(pill)
            addView(card)
        }

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val lp = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = dp(12)
            y = dp(120)
        }

        attachDrag(pill) { setExpanded(true) }
        attachDrag(card) { setExpanded(false) }

        windowManager.addView(root, lp)

        rootView = root
        params = lp
        collapsedPill = pill
        collapsedDot = dot
        collapsedTimer = pillTimer
        expandedCard = card
        titleText = titleView
        metaText = metaView
        timerText = bigTimer
        toggleButton = toggle
    }

    private fun removeOverlayView() {
        rootView?.let {
            try {
                windowManager.removeView(it)
            } catch (e: Exception) {
                // already gone
            }
        }
        rootView = null
        params = null
    }

    private fun updateLayout() {
        val root = rootView ?: return
        val lp = params ?: return
        try {
            windowManager.updateViewLayout(root, lp)
        } catch (e: Exception) {
            // view detached mid-update
        }
    }

    private fun clampToScreen(lp: WindowManager.LayoutParams) {
        val dm = resources.displayMetrics
        val maxX = maxOf(0, dm.widthPixels - (rootView?.width ?: 0))
        val maxY = maxOf(0, dm.heightPixels - (rootView?.height ?: 0))
        lp.x = lp.x.coerceIn(0, maxX)
        lp.y = lp.y.coerceIn(0, maxY)
    }

    /** Drag by touching [target]; a touch that doesn't move is a tap. */
    private fun attachDrag(target: View, onTap: () -> Unit) {
        var startX = 0
        var startY = 0
        var touchX = 0f
        var touchY = 0f
        var moved = false

        target.setOnTouchListener { _, event ->
            val lp = params
            if (lp == null) {
                false
            } else {
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        startX = lp.x
                        startY = lp.y
                        touchX = event.rawX
                        touchY = event.rawY
                        moved = false
                        true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = (event.rawX - touchX).toInt()
                        val dy = (event.rawY - touchY).toInt()
                        if (!moved && (Math.abs(dx) > touchSlop || Math.abs(dy) > touchSlop)) {
                            moved = true
                        }
                        if (moved) {
                            lp.x = startX + dx
                            lp.y = startY + dy
                            clampToScreen(lp)
                            updateLayout()
                        }
                        true
                    }
                    MotionEvent.ACTION_UP -> {
                        if (!moved) onTap()
                        true
                    }
                    else -> false
                }
            }
        }
    }

    private fun setExpanded(value: Boolean) {
        expanded = value
        collapsedPill?.visibility = if (value) View.GONE else View.VISIBLE
        expandedCard?.visibility = if (value) View.VISIBLE else View.GONE
        updateLayout()
        // After the new size is laid out, make sure it still fits on screen
        // (expanding near the right/bottom edge would otherwise overflow).
        rootView?.post {
            params?.let { clampToScreen(it) }
            updateLayout()
        }
        handler.removeCallbacks(autoCollapse)
        if (value) handler.postDelayed(autoCollapse, AUTO_COLLAPSE_MS)
    }

    private fun keepExpandedAwhile() {
        handler.removeCallbacks(autoCollapse)
        if (expanded) handler.postDelayed(autoCollapse, AUTO_COLLAPSE_MS)
    }

    // -------------------------------------------------------------- display

    private fun refreshAll() {
        titleText?.text = title
        metaText?.text = "Chap $chapter · $status"
        toggleButton?.text = if (running) "⏸ Dừng" else "▶ Đọc"
        collapsedDot?.background = oval(
            Color.parseColor(if (running) "#4CAF50" else "#FFB74D")
        )
        refreshTimer()
        handler.removeCallbacks(ticker)
        if (running) handler.postDelayed(ticker, 1000)
    }

    private fun refreshTimer() {
        val text = formatTime(elapsedSeconds())
        timerText?.text = text
        collapsedTimer?.text = text
    }

    // -------------------------------------------------------------- actions

    private fun bumpChapter(delta: Int) {
        keepExpandedAwhile()
        if (!sendToDart(mapOf("type" to "chapter", "delta" to delta))) return
        // Instant feedback; Dart then pushes the saved value, which wins.
        chapter = maxOf(0, chapter + delta)
        refreshAll()
    }

    private fun toggleTimer() {
        keepExpandedAwhile()
        if (!sendToDart(mapOf("type" to "toggleTimer"))) return
        val now = elapsedSeconds()
        baseSeconds = now
        baseAtMs = SystemClock.elapsedRealtime()
        running = !running
        refreshAll()
    }

    private fun openApp() {
        val launch = packageManager.getLaunchIntentForPackage(packageName) ?: return
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
        try {
            startActivity(launch)
            setExpanded(false)
        } catch (e: Exception) {
            Toast.makeText(this, "Không mở được app", Toast.LENGTH_SHORT).show()
        }
    }

    /** Returns false (and tells the user) if the Dart side isn't reachable. */
    private fun sendToDart(args: Map<String, Any>): Boolean {
        val channel = MainActivity.overlayMethodChannel
        if (channel == null) {
            Toast.makeText(
                this,
                "Hãy mở lại app để bong bóng đồng bộ.",
                Toast.LENGTH_SHORT
            ).show()
            return false
        }
        return try {
            channel.invokeMethod("quickAction", args)
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun notifyDartClosed() {
        try {
            MainActivity.overlayMethodChannel?.invokeMethod("overlayClosed", null)
        } catch (e: Exception) {
            // Dart side already gone
        }
    }
}