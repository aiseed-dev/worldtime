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
import java.text.SimpleDateFormat
import java.util.*

class WorldClockWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val ACTION_UPDATE_TIME = "net.timej.worldtime.UPDATE_TIME"
        private const val UPDATE_INTERVAL_MS = 60000L // 1分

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

            // setRepeatingの代わりにsetExactを使用し、受信時に次のアラームを設定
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
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        if (intent.action == ACTION_UPDATE_TIME) {
            // ウィジェットを更新
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val widgetIds = appWidgetManager.getAppWidgetIds(
                ComponentName(context, WorldClockWidgetProvider::class.java)
            )

            if (widgetIds.isNotEmpty()) {
                // ウィジェットが存在する場合のみ更新
                onUpdate(context, appWidgetManager, widgetIds)
                // 次のアラームをスケジュール
                scheduleUpdate(context)
            }
        }
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        // 最初のウィジェットが追加されたときにアラームを開始
        scheduleUpdate(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        // 最後のウィジェットが削除されたときにアラームをキャンセル
        cancelUpdate(context)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.world_clock_widget)

            // Flutterから保存されたタイムゾーン情報を取得
            val citiesJson = widgetData.getString("widget_cities", null)

            if (citiesJson != null) {
                try {
                    val cities = JSONArray(citiesJson)
                    updateCityViews(views, cities)
                } catch (e: Exception) {
                    hideAllCities(views)
                }
            } else {
                hideAllCities(views)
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

        // アラームが設定されていない場合は設定
        scheduleUpdate(context)
    }

    private fun updateCityViews(views: RemoteViews, cities: JSONArray) {
        val cityContainers = listOf(
            Triple(R.id.city1_container, R.id.city1_flag, Pair(R.id.city1_name, R.id.city1_time)),
            Triple(R.id.city2_container, R.id.city2_flag, Pair(R.id.city2_name, R.id.city2_time)),
            Triple(R.id.city3_container, R.id.city3_flag, Pair(R.id.city3_name, R.id.city3_time))
        )

        // まず全て非表示
        cityContainers.forEach { (containerId, _, _) ->
            views.setViewVisibility(containerId, View.GONE)
        }

        val timeFormat = SimpleDateFormat("HH:mm", Locale.getDefault())

        // 都市データを表示
        for (i in 0 until minOf(cities.length(), 3)) {
            val city = cities.getJSONObject(i)
            val (containerId, flagId, ids) = cityContainers[i]
            val (nameId, timeId) = ids

            val timezoneId = city.optString("timezone", "")
            val timeStr = if (timezoneId.isNotEmpty()) {
                try {
                    val tz = TimeZone.getTimeZone(timezoneId)
                    timeFormat.timeZone = tz
                    timeFormat.format(Date())
                } catch (e: Exception) {
                    "--:--"
                }
            } else {
                "--:--"
            }

            views.setViewVisibility(containerId, View.VISIBLE)
            views.setTextViewText(flagId, city.optString("flag", ""))
            views.setTextViewText(nameId, city.optString("name", ""))
            views.setTextViewText(timeId, timeStr)
        }
    }

    private fun hideAllCities(views: RemoteViews) {
        views.setViewVisibility(R.id.city1_container, View.GONE)
        views.setViewVisibility(R.id.city2_container, View.GONE)
        views.setViewVisibility(R.id.city3_container, View.GONE)
    }
}
