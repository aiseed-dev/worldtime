package net.timej.worldtime

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.BaseAdapter
import android.widget.ListView
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject

class WidgetConfigActivity : Activity() {

    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // ウィジェット追加がキャンセルされた場合のデフォルト結果
        setResult(RESULT_CANCELED)

        // ウィジェットIDを取得
        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        setContentView(R.layout.widget_config_activity)

        val listView = findViewById<ListView>(R.id.favorites_list)
        val emptyMessage = findViewById<TextView>(R.id.empty_message)

        // お気に入り一覧を取得
        val cities = loadFavoriteCities()

        if (cities.isEmpty()) {
            listView.visibility = View.GONE
            emptyMessage.visibility = View.VISIBLE
            return
        }

        listView.visibility = View.VISIBLE
        emptyMessage.visibility = View.GONE

        val adapter = CityListAdapter(this, cities)
        listView.adapter = adapter

        listView.setOnItemClickListener { _, _, position, _ ->
            val selectedCity = cities[position]
            saveCityForWidget(appWidgetId, selectedCity)
            completeWidgetSetup()
        }
    }

    private fun loadFavoriteCities(): List<JSONObject> {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val citiesJson = prefs.getString("widget_cities", null) ?: return emptyList()

        return try {
            val array = JSONArray(citiesJson)
            (0 until array.length()).map { array.getJSONObject(it) }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun saveCityForWidget(widgetId: Int, city: JSONObject) {
        val prefs = getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        prefs.edit().putString("widget_${widgetId}_city", city.toString()).apply()
    }

    private fun completeWidgetSetup() {
        // ウィジェットを更新
        val appWidgetManager = AppWidgetManager.getInstance(this)
        WorldClockWidgetProvider.updateSingleWidget(this, appWidgetManager, appWidgetId)

        // 次にサマータイムが切り替わる時刻の更新を予約
        WorldClockWidgetProvider.scheduleNextTransition(this)

        // 結果を設定して終了
        val resultValue = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
        setResult(RESULT_OK, resultValue)
        finish()
    }

    private class CityListAdapter(
        private val context: Context,
        private val cities: List<JSONObject>
    ) : BaseAdapter() {

        override fun getCount(): Int = cities.size

        override fun getItem(position: Int): JSONObject = cities[position]

        override fun getItemId(position: Int): Long = position.toLong()

        override fun getView(position: Int, convertView: View?, parent: ViewGroup?): View {
            val view = convertView ?: LayoutInflater.from(context)
                .inflate(R.layout.widget_config_item, parent, false)

            val city = cities[position]

            view.findViewById<TextView>(R.id.item_flag).text = city.optString("flag", "")
            view.findViewById<TextView>(R.id.item_name).text = city.optString("name", "")
            view.findViewById<TextView>(R.id.item_timezone).text = city.optString("timezone", "")

            return view
        }
    }
}
