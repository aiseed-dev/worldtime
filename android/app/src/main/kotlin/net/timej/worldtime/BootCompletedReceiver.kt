package net.timej.worldtime

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** 再起動やアプリの更新で予約が消えるので、ウィジェットを更新して予約し直す */
class BootCompletedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            WorldClockWidgetProvider.updateAll(context)
        }
    }
}
