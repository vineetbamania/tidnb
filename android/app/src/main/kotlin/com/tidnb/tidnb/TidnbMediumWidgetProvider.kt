package com.tidnb.tidnb

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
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
                    val countdown = widgetData.getString("vault_countdown", "ALL CLEAR") ?: "ALL CLEAR"
                    val title = widgetData.getString("vault_title", "VAULT CLEAR") ?: "VAULT CLEAR"
                    val verdict = widgetData.getString("vault_verdict", "[/// ZERO LOCKS ///]") ?: "[/// ZERO LOCKS ///]"
                    val price = widgetData.getString("vault_price", "INR 0") ?: "INR 0"
                    val resisted = widgetData.getString("vault_resisted_count", "⚡ 0 cravings resisted") ?: "⚡ 0 cravings resisted"

                    setTextViewText(R.id.widget_vault_countdown, countdown)
                    setTextViewText(R.id.widget_vault_title, title)
                    setTextViewText(R.id.widget_vault_verdict, verdict)
                    setTextViewText(R.id.widget_vault_price, price)
                    setTextViewText(R.id.widget_vault_resisted, resisted)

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
