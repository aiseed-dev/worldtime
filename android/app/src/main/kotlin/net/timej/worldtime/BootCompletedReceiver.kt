package net.timej.worldtime

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent

class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {

            // ウィジェットが存在するか確認
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val widgetIds = appWidgetManager.getAppWidgetIds(
                ComponentName(context, WorldClockWidgetProvider::class.java)
            )

            if (widgetIds.isNotEmpty()) {
                // ウィジェットが存在する場合、アラームを再スケジュール
                WorldClockWidgetProvider.scheduleUpdate(context)
            }
        }
    }
}
