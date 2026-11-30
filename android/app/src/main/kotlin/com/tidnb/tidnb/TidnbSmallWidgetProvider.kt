package com.tidnb.tidnb

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class TidnbSmallWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            try {
                val views = RemoteViews(context.packageName, R.layout.tidnb_small_widget).apply {
                    val freedomDays = widgetData.getString("headline_freedom_days", "+0.0D") ?: "+0.0D"
                    val savedAmount = widgetData.getString("headline_saved_amount", "INR 0 SAVED") ?: "INR 0 SAVED"
                    val streak = widgetData.getString("restraint_streak_label", "🔥 0-DAY STREAK") ?: "🔥 0-DAY STREAK"

                    setTextViewText(R.id.widget_freedom_days, freedomDays)
                    setTextViewText(R.id.widget_saved_amount, savedAmount)
                    setTextViewText(R.id.widget_streak_label, streak)

                    val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("tidnb://home")
                    )
                    setOnClickPendingIntent(R.id.small_widget_container, pendingIntent)
                }
                appWidgetManager.updateAppWidget(widgetId, views)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
