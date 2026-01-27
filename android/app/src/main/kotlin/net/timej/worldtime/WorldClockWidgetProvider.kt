package net.timej.worldtime

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.*

class WorldClockWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.world_clock_widget)

            // Flutterから保存されたデータを取得
            val citiesJson = widgetData.getString("widget_cities", null)

            if (citiesJson != null) {
                try {
                    val cities = JSONArray(citiesJson)
                    updateCityViews(views, cities)
                } catch (e: Exception) {
                    // エラー時はデフォルト表示
                    hideAllCities(views)
                }
            } else {
                hideAllCities(views)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun updateCityViews(views: RemoteViews, cities: JSONArray) {
        val cityContainers = listOf(
            Triple(R.id.city1_container, R.id.city1_flag, Triple(R.id.city1_name, R.id.city1_time, R.id.city1_diff)),
            Triple(R.id.city2_container, R.id.city2_flag, Triple(R.id.city2_name, R.id.city2_time, R.id.city2_diff)),
            Triple(R.id.city3_container, R.id.city3_flag, Triple(R.id.city3_name, R.id.city3_time, R.id.city3_diff))
        )

        // まず全て非表示
        cityContainers.forEach { (containerId, _, _) ->
            views.setViewVisibility(containerId, View.GONE)
        }

        // 都市データを表示
        for (i in 0 until minOf(cities.length(), 3)) {
            val city = cities.getJSONObject(i)
            val (containerId, flagId, ids) = cityContainers[i]
            val (nameId, timeId, diffId) = ids

            views.setViewVisibility(containerId, View.VISIBLE)
            views.setTextViewText(flagId, city.optString("flag", ""))
            views.setTextViewText(nameId, city.optString("name", ""))
            views.setTextViewText(timeId, city.optString("time", "--:--"))
            views.setTextViewText(diffId, city.optString("diff", ""))
        }
    }

    private fun hideAllCities(views: RemoteViews) {
        views.setViewVisibility(R.id.city1_container, View.GONE)
        views.setViewVisibility(R.id.city2_container, View.GONE)
        views.setViewVisibility(R.id.city3_container, View.GONE)
    }
}
