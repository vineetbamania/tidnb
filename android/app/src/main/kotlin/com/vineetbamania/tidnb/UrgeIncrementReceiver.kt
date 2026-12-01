package com.vineetbamania.tidnb

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class UrgeIncrementReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == TidnbUrgeCounterWidgetProvider.ACTION_INCREMENT_URGE) {
            val urgeId = intent.getStringExtra(TidnbUrgeCounterWidgetProvider.EXTRA_URGE_ID)
            if (!urgeId.isNullOrEmpty()) {
                TidnbUrgeCounterWidgetProvider.handleIncrement(context, urgeId)
            }
        }
    }
}
