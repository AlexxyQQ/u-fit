package com.aayus.ultima_companion

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log

class WatchLinkService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    buildNotification(),
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE,
                )
            } else {
                startForeground(NOTIFICATION_ID, buildNotification())
            }
        } catch (e: RuntimeException) {
            // SecurityException: no Bluetooth permission. Otherwise Android refused a
            // foreground start from the background.
            Log.w(TAG, "Could not run in the foreground", e)
            stopSelf()
            return START_NOT_STICKY
        }
        if (!KeepAliveState.wanted(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        AppEngine.ensureRunning(applicationContext)
        return START_STICKY
    }

    @Suppress("DEPRECATION")
    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    getString(R.string.watch_link_channel),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
            Notification.Builder(this, CHANNEL_ID)
        } else {
            Notification.Builder(this)
        }
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE,
        )
        return builder
            .setSmallIcon(R.drawable.ic_watch_link)
            .setContentTitle(getString(R.string.watch_link_title))
            .setContentText(getString(R.string.watch_link_text))
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }

    companion object {
        private const val TAG = "WatchLinkService"
        private const val CHANNEL_ID = "watch_link"
        private const val NOTIFICATION_ID = 1

        fun start(context: Context) {
            KeepAliveState.set(context, true)
            val intent = Intent(context, WatchLinkService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            KeepAliveState.set(context, false)
            context.stopService(Intent(context, WatchLinkService::class.java))
        }
    }
}
