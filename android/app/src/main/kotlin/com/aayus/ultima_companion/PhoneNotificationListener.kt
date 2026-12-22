package com.aayus.ultima_companion

import android.app.Notification
import android.content.pm.PackageManager
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.telecom.TelecomManager

class PhoneNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val posted = sbn ?: return
        val sink = PhoneBridge.notificationSink ?: return
        if (posted.packageName == packageName) return

        val notification = posted.notification
        val ignored = Notification.FLAG_ONGOING_EVENT or
            Notification.FLAG_FOREGROUND_SERVICE or
            Notification.FLAG_GROUP_SUMMARY
        if (notification.flags and ignored != 0) return
        if (isDialerCall(posted.packageName, notification)) return
        if (notification.category == Notification.CATEGORY_TRANSPORT) return

        val extras = notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = (
            extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
                ?: extras.getCharSequence(Notification.EXTRA_TEXT)
            )?.toString().orEmpty()
        if (title.isEmpty() && text.isEmpty()) return

        sink.success(
            mapOf(
                "packageName" to posted.packageName,
                "appName" to appName(posted.packageName),
                "title" to title,
                "text" to text,
                "postTime" to posted.postTime,
                "isSmsApp" to (posted.packageName == Telephony.Sms.getDefaultSmsPackage(this)),
            ),
        )
    }

    // Cellular calls are forwarded from the call state, not from the dialer's notification.
    private fun isDialerCall(source: String, notification: Notification): Boolean {
        val isCall = notification.category == Notification.CATEGORY_CALL ||
            notification.category == "missed_call"
        return isCall &&
            source == getSystemService(TelecomManager::class.java).defaultDialerPackage
    }

    private fun appName(source: String): String =
        try {
            packageManager.getApplicationLabel(
                packageManager.getApplicationInfo(source, 0),
            ).toString()
        } catch (_: PackageManager.NameNotFoundException) {
            source
        }
}
