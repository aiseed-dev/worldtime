package net.timej.worldtime

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.util.Locale
import java.util.TimeZone

class WorldClockWidgetProvider : HomeWidgetProvider() {

    companion object {
        private const val ACTION_UPDATE_TIME = "net.timej.worldtime.UPDATE_TIME"
        private const val PREFS_NAME = "HomeWidgetPreferences"

        private const val TRANSITION_WINDOW_MILLIS = 10 * 60 * 1000L

        private fun widgetIds(context: Context): IntArray =
            AppWidgetManager.getInstance(context).getAppWidgetIds(
                ComponentName(context, WorldClockWidgetProvider::class.java)
            )

        /** 全ウィジェットを描き直し、次の更新を予約する */
        fun updateAll(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            widgetIds(context).forEach { updateSingleWidget(context, appWidgetManager, it) }
            scheduleNextTransition(context)
        }

        private fun transitionIntent(context: Context): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, WorldClockWidgetProvider::class.java).apply {
                    action = ACTION_UPDATE_TIME
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

        /**
         * サマータイムなどで次に UTC オフセットが変わる時刻に、更新を予約する。
         *
         * 時刻の表示は TextClock が進めるので、更新が必要なのはこのときだけ。
         * 正確なアラームの権限は使わないため、10 分ほど遅れることがある。
         * 予約が消えても、30 分ごとの更新（updatePeriodMillis）で追いつく
         */
        fun scheduleNextTransition(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val now = System.currentTimeMillis()
            val next = widgetIds(context).toList()
                .mapNotNull { id -> cityOf(prefs, id)?.let { nextTransition(it, now) } }
                .minOrNull()

            val pendingIntent = transitionIntent(context)
            if (next == null) {
                alarmManager.cancel(pendingIntent)
            } else {
                alarmManager.setWindow(
                    AlarmManager.RTC, next, TRANSITION_WINDOW_MILLIS, pendingIntent
                )
            }
        }

        fun cancelUpdate(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.cancel(transitionIntent(context))
        }

        /** ウィジェットに設定した都市の最新データ。未設定・壊れているときは null */
        private fun cityOf(prefs: SharedPreferences, widgetId: Int): JSONObject? {
            val cityJson = prefs.getString("widget_${widgetId}_city", null) ?: return null
            return try {
                latestCityData(prefs, JSONObject(cityJson))
            } catch (e: Exception) {
                null
            }
        }

        /**
         * 単一ウィジェットを更新（設定画面からも呼び出し可能）
         */
        fun updateSingleWidget(context: Context, appWidgetManager: AppWidgetManager, widgetId: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.world_clock_widget)

            // このウィジェット用の都市データを取得
            val city = cityOf(prefs, widgetId)
            if (city != null) {
                updateCityView(views, city)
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

        /** アプリの表で、次にオフセットが変わる時刻。表の期限が先ならその時刻 */
        private fun nextTransition(city: JSONObject, nowMillis: Long): Long? {
            val until = city.optLong("offsetsUntil", 0L)
            if (nowMillis >= until) return null
            val offsets = city.optJSONArray("offsets") ?: return null
            return try {
                (0 until offsets.length())
                    .map { offsets.getJSONArray(it).getLong(0) }
                    .firstOrNull { it > nowMillis } ?: until
            } catch (e: Exception) {
                null
            }
        }

        /** TextClock に渡すタイムゾーン ID（GMT+09:00 の形） */
        private fun gmtId(offsetSeconds: Int): String {
            val minutes = Math.abs(offsetSeconds) / 60
            val sign = if (offsetSeconds < 0) '-' else '+'
            return String.format(Locale.ROOT, "GMT%c%02d:%02d", sign, minutes / 60, minutes % 60)
        }

        /** 表示に使うタイムゾーン ID。分からないときは null */
        private fun displayZoneId(city: JSONObject): String? {
            val appOffset = try {
                offsetFromAppData(city, System.currentTimeMillis())
            } catch (e: Exception) {
                null
            }
            if (appOffset != null) return gmtId(appOffset)

            val timezoneId = city.optString("timezone", "")
            if (timezoneId.isEmpty()) return null
            // getTimeZone は未知の ID でも例外を投げず GMT を返すため、
            // 端末が知らない ID は表示しない（GMT 自体の ID は許可）
            val known = TimeZone.getTimeZone(timezoneId).id != "GMT" ||
                timezoneId == "GMT" || timezoneId == "Etc/GMT" || timezoneId == "UTC"
            return if (known) timezoneId else null
        }

        private fun updateCityView(views: RemoteViews, city: JSONObject) {
            val zoneId = displayZoneId(city)
            // 端末の 12/24 時間設定によらず同じ形で表示する
            val format = if (zoneId != null) "HH:mm" else "'--:--'"

            views.setViewVisibility(R.id.city1_container, View.VISIBLE)
            views.setViewVisibility(R.id.no_city_text, View.GONE)
            views.setTextViewText(R.id.city1_flag, city.optString("flag", ""))
            views.setTextViewText(R.id.city1_name, city.optString("name", ""))
            views.setCharSequence(R.id.city1_time, "setFormat12Hour", format)
            views.setCharSequence(R.id.city1_time, "setFormat24Hour", format)
            views.setString(R.id.city1_time, "setTimeZone", zoneId ?: "GMT")
        }

        private fun showNoCityState(views: RemoteViews) {
            views.setViewVisibility(R.id.city1_container, View.GONE)
            views.setViewVisibility(R.id.no_city_text, View.VISIBLE)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        if (intent.action == ACTION_UPDATE_TIME) {
            updateAll(context)
        }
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
        scheduleNextTransition(context)
    }
}
