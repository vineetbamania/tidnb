package com.vineetbamania.tidnb

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class TidnbMediumWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            try {
                val views = RemoteViews(context.packageName, R.layout.tidnb_medium_widget).apply {
                    val activeCount = widgetData.getString("active_vault_count", "0")?.toIntOrNull() ?: 0
                    val countdown = widgetData.getString("vault_countdown", "ALL CLEAR") ?: "ALL CLEAR"
                    val title = widgetData.getString("vault_title", "VAULT CLEAR") ?: "VAULT CLEAR"

                    val isLocked = activeCount > 0 || (title != "VAULT CLEAR" && countdown != "ALL CLEAR")
                    val statusText = if (isLocked) {
                        val lockLabel = if (activeCount > 0) "$activeCount LOCKED" else "1 LOCKED"
                        "● $lockLabel • $countdown"
                    } else {
                        "● ALL CLEAR"
                    }
                    val detailText = if (isLocked) title else "No active cooling vaults"
                    val statusColor = Color.parseColor(if (isLocked) "#FFB000" else "#CCFF00")

                    setTextViewText(R.id.widget_status_label, statusText)
                    setTextColor(R.id.widget_status_label, statusColor)
                    setTextViewText(R.id.widget_vault_title, detailText)

                    val logUrgeIntent = HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("tidnb://log_urge")
                    )
                    setOnClickPendingIntent(R.id.widget_log_urge_button, logUrgeIntent)

                    val homeIntent = HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("tidnb://home")
                    )
                    setOnClickPendingIntent(R.id.medium_widget_container, homeIntent)
                }
                appWidgetManager.updateAppWidget(widgetId, views)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
