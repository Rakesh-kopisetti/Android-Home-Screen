package com.example.widgetboard

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class TaskWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.task_counter_widget_layout).apply {
                // Get data from SharedPreferences
                val pendingTaskCount = widgetData.getInt("pending_task_count", 0)
                setTextViewText(R.id.widget_task_count, pendingTaskCount.toString())

                // Set up the click handler to deep link into the app
                val intent = android.content.Intent(context, MainActivity::class.java)
                intent.data = Uri.parse("widgetboard://tasks")
                intent.flags = android.content.Intent.FLAG_ACTIVITY_NEW_TASK or android.content.Intent.FLAG_ACTIVITY_CLEAR_TOP
                
                val pendingIntent = android.app.PendingIntent.getActivity(
                    context,
                    1,
                    intent,
                    android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
