package com.vineetbamania.tidnb

import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray
import java.io.File

data class UrgeCounterRow(
    val id: String,
    val title: String,
    val count: Int
)

class TidnbUrgeCounterService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return TidnbUrgeCounterFactory(applicationContext)
    }
}

class TidnbUrgeCounterFactory(
    private val context: Context
) : RemoteViewsService.RemoteViewsFactory {

    private var items: List<UrgeCounterRow> = emptyList()

    override fun onCreate() {
        loadItems()
    }

    override fun onDataSetChanged() {
        loadItems()
    }

    override fun onDestroy() {
        items = emptyList()
    }

    override fun getCount(): Int = items.size

    override fun getViewAt(position: Int): RemoteViews {
        if (position < 0 || position >= items.size) {
            return RemoteViews(context.packageName, R.layout.tidnb_urge_counter_item)
        }
        val item = items[position]
        return RemoteViews(context.packageName, R.layout.tidnb_urge_counter_item).apply {
            setTextViewText(R.id.urge_row_title, item.title)
            setTextViewText(R.id.urge_row_count, "${item.count}x")

            val fillInIntent = Intent().apply {
                putExtra(TidnbUrgeCounterWidgetProvider.EXTRA_URGE_ID, item.id)
            }
            setOnClickFillInIntent(R.id.urge_row_plus_button, fillInIntent)
        }
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long {
        return if (position in items.indices) items[position].id.hashCode().toLong() else position.toLong()
    }

    override fun hasStableIds(): Boolean = true

    private fun loadItems() {
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val rawJson = prefs.getString("active_urges_json", null)
        if (!rawJson.isNullOrEmpty()) {
            try {
                val arr = JSONArray(rawJson)
                val parsed = mutableListOf<UrgeCounterRow>()
                for (i in 0 until arr.length()) {
                    val obj = arr.getJSONObject(i)
                    parsed.add(
                        UrgeCounterRow(
                            id = obj.getString("id"),
                            title = obj.getString("title"),
                            count = obj.optInt("count", 0)
                        )
                    )
                }
                items = parsed
                return
            } catch (_: Exception) {
                // Fall back to SQLite lookup below
            }
        }
        items = loadFromSqlite()
    }

    private fun loadFromSqlite(): List<UrgeCounterRow> {
        val dbFile: File = context.getDatabasePath("tidnb.db")
        if (!dbFile.exists()) return emptyList()
        val result = mutableListOf<UrgeCounterRow>()
        var db: SQLiteDatabase? = null
        try {
            db = SQLiteDatabase.openDatabase(dbFile.absolutePath, null, SQLiteDatabase.OPEN_READONLY)
            db.rawQuery("PRAGMA busy_timeout = 3000", null).close()
            val cursor = db.rawQuery(
                "SELECT id, title, cravings_resisted_count FROM urges WHERE status = 'active_vault' ORDER BY unlock_at ASC",
                null
            )
            cursor.use { c ->
                while (c.moveToNext()) {
                    result.add(
                        UrgeCounterRow(
                            id = c.getString(0),
                            title = c.getString(1),
                            count = c.getInt(2)
                        )
                    )
                }
            }
        } catch (_: Exception) {
            return emptyList()
        } finally {
            db?.close()
        }
        return result
    }
}
