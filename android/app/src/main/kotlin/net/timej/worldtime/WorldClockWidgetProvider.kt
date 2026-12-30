package net.timej.worldtime

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.*

class WorldClockWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val ACTION_UPDATE_TIME = "net.timej.worldtime.UPDATE_TIME"
        private const val PREFS_NAME = "HomeWidgetPreferences"

        fun scheduleUpdate(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, WorldClockWidgetProvider::class.java).apply {
                action = ACTION_UPDATE_TIME
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            // 次の分の0秒にアラームを設定
            val calendar = Calendar.getInstance()
            calendar.set(Calendar.SECOND, 0)
            calendar.set(Calendar.MILLISECOND, 0)
            calendar.add(Calendar.MINUTE, 1)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC,
                    calendar.timeInMillis,
                    pendingIntent
                )
            } else {
                alarmManager.setExact(
                    AlarmManager.RTC,
                    calendar.timeInMillis,
                    pendingIntent
                )
            }
        }

        fun cancelUpdate(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, WorldClockWidgetProvider::class.java).apply {
                action = ACTION_UPDATE_TIME
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            alarmManager.cancel(pendingIntent)
        }

        /**
         * 単一ウィジェットを更新（設定画面からも呼び出し可能）
         */
        fun updateSingleWidget(context: Context, appWidgetManager: AppWidgetManager, widgetId: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.world_clock_widget)

            // このウィジェット用の都市データを取得
            val cityJson = prefs.getString("widget_${widgetId}_city", null)

            if (cityJson != null) {
                try {
                    val city = latestCityData(prefs, JSONObject(cityJson))
                    updateCityView(views, city)
                } catch (e: Exception) {
                    showNoCityState(views)
                }
            } else {
                showNoCityState(views)
            }

            // ウィジェットタップでアプリを起動
            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }

        /**
         * 設定時に保存した都市データは古くなるので、アプリが最新に更新した
         * widget_cities から同じタイムゾーンの都市を探して使う
         */
        private fun latestCityData(prefs: SharedPreferences, saved: JSONObject): JSONObject {
            val timezoneId = saved.optString("timezone", "")
            val citiesJson = prefs.getString("widget_cities", null) ?: return saved
            return try {
                val cities = JSONArray(citiesJson)
                (0 until cities.length())
                    .map { cities.getJSONObject(it) }
                    .firstOrNull { it.optString("timezone", "") == timezoneId }
                    ?: saved
            } catch (e: Exception) {
                saved
            }
        }

        /**
         * アプリの tzdata で計算した UTC オフセット（秒）。
         * offsets は [[開始ミリ秒, オフセット秒], ...]、offsetsUntil まで有効。
         * 表がない・期限切れのときは null（端末 OS の tzdata を使う）
         */
        private fun offsetFromAppData(city: JSONObject, nowMillis: Long): Int? {
            val offsets = city.optJSONArray("offsets") ?: return null
            if (nowMillis >= city.optLong("offsetsUntil", 0L)) return null
            var result: Int? = null
            for (i in 0 until offsets.length()) {
                val entry = offsets.getJSONArray(i)
                if (entry.getLong(0) <= nowMillis) {
                    result = entry.getInt(1)
                } else {
                    break
                }
            }
            return result
        }

        private fun updateCityView(views: RemoteViews, city: JSONObject) {
            val timeFormat = SimpleDateFormat("HH:mm", Locale.getDefault())
            val now = Date()

            val timezoneId = city.optString("timezone", "")
            val appOffset = try {
                offsetFromAppData(city, now.time)
            } catch (e: Exception) {
                null
            }
            val timeStr = if (appOffset != null) {
                timeFormat.timeZone = SimpleTimeZone(appOffset * 1000, timezoneId)
                timeFormat.format(now)
            } else if (timezoneId.isNotEmpty()) {
                try {
                    // getTimeZoneは未知のIDでも例外を投げずGMTを返すため、
                    // 端末が知らないIDはエラー表示にする（GMT自体のIDは許可）
                    val tz = TimeZone.getTimeZone(timezoneId)
                    if (tz.id == "GMT" && timezoneId != "GMT" &&
                        timezoneId != "Etc/GMT" && timezoneId != "UTC"
                    ) {
                        "--:--"
                    } else {
                        timeFormat.timeZone = tz
                        timeFormat.format(now)
                    }
                } catch (e: Exception) {
                    "--:--"
                }
            } else {
                "--:--"
            }

            views.setViewVisibility(R.id.city1_container, View.VISIBLE)
            views.setViewVisibility(R.id.no_city_text, View.GONE)
            views.setTextViewText(R.id.city1_flag, city.optString("flag", ""))
            views.setTextViewText(R.id.city1_name, city.optString("name", ""))
            views.setTextViewText(R.id.city1_time, timeStr)
        }

        private fun showNoCityState(views: RemoteViews) {
            views.setViewVisibility(R.id.city1_container, View.GONE)
            views.setViewVisibility(R.id.no_city_text, View.VISIBLE)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        if (intent.action == ACTION_UPDATE_TIME) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val widgetIds = appWidgetManager.getAppWidgetIds(
                ComponentName(context, WorldClockWidgetProvider::class.java)
            )

            if (widgetIds.isNotEmpty()) {
                widgetIds.forEach { widgetId ->
                    updateSingleWidget(context, appWidgetManager, widgetId)
                }
                scheduleUpdate(context)
            }
        }
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleUpdate(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelUpdate(context)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        // 削除されたウィジェットの都市データをクリーンアップ
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()
        appWidgetIds.forEach { widgetId ->
            editor.remove("widget_${widgetId}_city")
        }
        editor.apply()
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            updateSingleWidget(context, appWidgetManager, widgetId)
        }
        scheduleUpdate(context)
    }
}
