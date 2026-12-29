package com.blreading.bl_reading_manager

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/** Widget "Đọc tiếp" trên màn hình chính. */
class ResumeWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val title = context.getSharedPreferences("resume_widget", Context.MODE_PRIVATE)
            .getString("title", null) ?: "Mở truyện đang đọc"
        val open = Intent(context, MainActivity::class.java)
            .setAction("readscape.RESUME")
            .putExtra("resume", true)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val tap = PendingIntent.getActivity(
            context, 0, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.resume_widget)
            views.setTextViewText(R.id.resume_title, title)
            views.setOnClickPendingIntent(R.id.resume_root, tap)
            manager.updateAppWidget(id, views)
        }
    }

    companion object {
        fun save(context: Context, title: String) {
            context.getSharedPreferences("resume_widget", Context.MODE_PRIVATE)
                .edit().putString("title", title).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, ResumeWidget::class.java))
            ResumeWidget().onUpdate(context, manager, ids)
        }
    }
}
