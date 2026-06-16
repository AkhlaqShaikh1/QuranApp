package com.tajweedquran.quran_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class TasbeehWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_INCREMENT = "com.tajweedquran.quran_app.ACTION_INCREMENT"
        const val ACTION_RESET = "com.tajweedquran.quran_app.ACTION_RESET"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        when (intent.action) {
            ACTION_INCREMENT -> {
                val prefs = HomeWidgetPlugin.getData(context)
                val count = prefs.getInt("tasbeeh_count", 0) + 1
                prefs.edit().putInt("tasbeeh_count", count).apply()
                refreshAllWidgets(context)
            }
            ACTION_RESET -> {
                val prefs = HomeWidgetPlugin.getData(context)
                prefs.edit().putInt("tasbeeh_count", 0).apply()
                refreshAllWidgets(context)
            }
        }
    }

    private fun refreshAllWidgets(context: Context) {
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val ids = appWidgetManager.getAppWidgetIds(
            android.content.ComponentName(context, TasbeehWidgetProvider::class.java)
        )
        for (id in ids) {
            updateWidget(context, appWidgetManager, id)
        }
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val widgetData = HomeWidgetPlugin.getData(context)
        val name = widgetData.getString("tasbeeh_name", "SubhanAllah") ?: "SubhanAllah"
        val arabic = widgetData.getString("tasbeeh_arabic", "سُبْحَانَ اللَّهِ") ?: "سُبْحَانَ اللَّهِ"
        val count = widgetData.getInt("tasbeeh_count", 0)
        val target = widgetData.getInt("tasbeeh_target", 33)

        val incrementIntent = Intent(context, TasbeehWidgetProvider::class.java).apply {
            action = ACTION_INCREMENT
        }
        val incrementPending = PendingIntent.getBroadcast(
            context, 0, incrementIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        )

        val resetIntent = Intent(context, TasbeehWidgetProvider::class.java).apply {
            action = ACTION_RESET
        }
        val resetPending = PendingIntent.getBroadcast(
            context, 1, resetIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        )

        val views = RemoteViews(context.packageName, R.layout.tasbeeh_widget).apply {
            setTextViewText(R.id.tasbeeh_name, name)
            setTextViewText(R.id.tasbeeh_arabic, arabic)
            setTextViewText(R.id.tasbeeh_count, count.toString())
            setTextViewText(R.id.tasbeeh_target, "of $target")
            setOnClickPendingIntent(R.id.tasbeeh_tap, incrementPending)
            setOnClickPendingIntent(R.id.tasbeeh_count, incrementPending)
            setOnClickPendingIntent(R.id.tasbeeh_arabic, incrementPending)
            setOnClickPendingIntent(R.id.tasbeeh_reset, resetPending)
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
