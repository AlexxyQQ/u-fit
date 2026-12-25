package com.aayus.ultima_companion

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

// Brings the watch link back after a reboot or an app update.
// connectedDevice is not one of the foreground service types Android 14 and 15
// refuse to start from BOOT_COMPLETED.
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED &&
            intent.action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            return
        }
        if (!KeepAliveState.wanted(context)) return
        try {
            WatchLinkService.start(context)
        } catch (e: RuntimeException) {
            Log.w("BootReceiver", "Could not restart the watch link", e)
        }
    }
}
