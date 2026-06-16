package com.tajweedquran.quran_app

import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray

class DuaWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return DuaRemoteViewsFactory(applicationContext)
    }
}

class DuaRemoteViewsFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {

    private var duas: List<DuaItem> = emptyList()

    data class DuaItem(val title: String, val arabic: String, val translation: String)

    override fun onCreate() {}

    override fun onDataSetChanged() {
        val widgetData = HomeWidgetPlugin.getData(context)
        val duasJson = widgetData.getString("duas", "[]") ?: "[]"

        try {
            val jsonArray = JSONArray(duasJson)
            val list = mutableListOf<DuaItem>()
            for (i in 0 until jsonArray.length()) {
                val obj = jsonArray.getJSONObject(i)
                list.add(
                    DuaItem(
                        title = obj.getString("title"),
                        arabic = obj.getString("arabic"),
                        translation = obj.getString("translation")
                    )
                )
            }
            duas = list
        } catch (e: Exception) {
            duas = emptyList()
        }
    }

    override fun onDestroy() {
        duas = emptyList()
    }

    override fun getCount(): Int = duas.size

    override fun getViewAt(position: Int): RemoteViews {
        val dua = duas[position]
        return RemoteViews(context.packageName, R.layout.dua_widget_item).apply {
            setTextViewText(R.id.dua_title, dua.title)
            setTextViewText(R.id.dua_arabic, dua.arabic)
            setTextViewText(R.id.dua_translation, dua.translation)
        }
    }

    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 1
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true
}
