package com.vineetbamania.tidnb

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.database.sqlite.SQLiteDatabase
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import java.io.File

class TidnbUrgeCounterWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val ACTION_INCREMENT_URGE = "com.vineetbamania.tidnb.ACTION_INCREMENT_URGE"
        const val EXTRA_URGE_ID = "urge_id"

        fun handleIncrement(context: Context, urgeId: String) {
            incrementUrgeInSqlite(context, urgeId)
            incrementUrgeInPrefs(context, urgeId)

            val appWidgetManager = AppWidgetManager.getInstance(context)
            val counterComponent = ComponentName(context, TidnbUrgeCounterWidgetProvider::class.java)
            val counterIds = appWidgetManager.getAppWidgetIds(counterComponent)
            if (counterIds.isNotEmpty()) {
                appWidgetManager.notifyAppWidgetViewDataChanged(counterIds, R.id.urge_counter_list)
            }
        }

        private fun incrementUrgeInSqlite(context: Context, urgeId: String) {
            val dbFile: File = context.getDatabasePath("tidnb.db")
            if (!dbFile.exists()) return
            var db: SQLiteDatabase? = null
            try {
                db = SQLiteDatabase.openDatabase(dbFile.absolutePath, null, SQLiteDatabase.OPEN_READWRITE)
                db.rawQuery("PRAGMA busy_timeout = 3000", null).close()
                db.execSQL(
                    "UPDATE urges SET cravings_resisted_count = cravings_resisted_count + 1 WHERE id = ? AND status = 'active_vault'",
                    arrayOf(urgeId)
                )
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                db?.close()
            }
        }

        private fun incrementUrgeInPrefs(context: Context, urgeId: String): Int? {
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            val rawJson = prefs.getString("active_urges_json", null)
            var matchedNearestCount: Int? = null
            if (!rawJson.isNullOrEmpty()) {
                try {
                    val arr = JSONArray(rawJson)
                    for (i in 0 until arr.length()) {
                        val obj = arr.getJSONObject(i)
                        if (obj.optString("id") == urgeId) {
                            val updated = obj.optInt("count", 0) + 1
                            obj.put("count", updated)
                            if (i == 0) matchedNearestCount = updated
                            break
                        }
                    }
                    prefs.edit().putString("active_urges_json", arr.toString()).commit()
                    return matchedNearestCount
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            // Rebuild JSON cache from SQLite if SharedPreferences cache was missing
            val dbFile: File = context.getDatabasePath("tidnb.db")
            if (!dbFile.exists()) return null
            var db: SQLiteDatabase? = null
            try {
                db = SQLiteDatabase.openDatabase(dbFile.absolutePath, null, SQLiteDatabase.OPEN_READONLY)
                db.rawQuery("PRAGMA busy_timeout = 3000", null).close()
                val cursor = db.rawQuery(
                    "SELECT id, title, cravings_resisted_count FROM urges WHERE status = 'active_vault' ORDER BY unlock_at ASC",
                    null
                )
                val arr = JSONArray()
                cursor.use { c ->
                    var index = 0
                    while (c.moveToNext()) {
                        val rowId = c.getString(0)
                        val count = c.getInt(2)
                        val obj = org.json.JSONObject()
                        obj.put("id", rowId)
                        obj.put("title", c.getString(1))
                        obj.put("count", count)
                        arr.put(obj)
                        if (index == 0 && rowId == urgeId) {
                            matchedNearestCount = count
                        }
                        index++
                    }
                }
                prefs.edit().putString("active_urges_json", arr.toString()).commit()
            } catch (e: Exception) {
                e.printStackTrace()
            } finally {
                db?.close()
            }
            return matchedNearestCount
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            try {
                val serviceIntent = Intent(context, TidnbUrgeCounterService::class.java).apply {
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                    data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                }

                val incrementTemplateIntent = Intent(context, UrgeIncrementReceiver::class.java).apply {
                    action = ACTION_INCREMENT_URGE
                }
                val templateFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                } else {
                    PendingIntent.FLAG_UPDATE_CURRENT
                }
                val incrementTemplatePendingIntent = PendingIntent.getBroadcast(
                    context,
                    widgetId,
                    incrementTemplateIntent,
                    templateFlags
                )

                val logUrgeIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("tidnb://log_urge")
                )

                val homeIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("tidnb://home")
                )

                val views = RemoteViews(context.packageName, R.layout.tidnb_urge_counter_widget).apply {
                    setRemoteAdapter(R.id.urge_counter_list, serviceIntent)
                    setEmptyView(R.id.urge_counter_list, R.id.urge_counter_empty)
                    setPendingIntentTemplate(R.id.urge_counter_list, incrementTemplatePendingIntent)
                    setOnClickPendingIntent(R.id.urge_widget_log_button, logUrgeIntent)
                    setOnClickPendingIntent(R.id.urge_widget_header, homeIntent)
                }

                appWidgetManager.updateAppWidget(widgetId, views)
                appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.urge_counter_list)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }
}
