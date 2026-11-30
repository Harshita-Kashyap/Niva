package com.example.niva

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Niva home-screen widget: today's progress, the next routine, and a Done button.
 * Data is pushed from Flutter (lib/app/widget_sync.dart). If the snapshot is from a
 * previous day it shows a neutral "open Niva" state instead of stale numbers.
 */
class NivaWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val fresh = widgetData.getString("widget_date", "") == today

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.niva_widget)

            if (fresh) {
                views.setTextViewText(R.id.widget_title, widgetData.getString("widget_title", "Niva") ?: "Niva")
                views.setTextViewText(R.id.widget_next, widgetData.getString("widget_next", "") ?: "")
                views.setTextViewText(R.id.widget_sub, widgetData.getString("widget_sub", "") ?: "")
                views.setProgressBar(R.id.widget_progress, 100, widgetData.getInt("widget_percent", 0), false)
                val hasNext = widgetData.getInt("widget_has_next", 0) == 1
                views.setViewVisibility(R.id.widget_done, if (hasNext) View.VISIBLE else View.GONE)
            } else {
                views.setTextViewText(R.id.widget_title, "Niva")
                views.setTextViewText(R.id.widget_next, "Tap to plan your day 🌿")
                views.setTextViewText(R.id.widget_sub, "")
                views.setProgressBar(R.id.widget_progress, 100, 0, false)
                views.setViewVisibility(R.id.widget_done, View.GONE)
            }

            // Tap anywhere: open the app.
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            )
            // Tap "Done": mark the shown routine without opening the app.
            views.setOnClickPendingIntent(
                R.id.widget_done,
                HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("niva://done"))
            )

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
