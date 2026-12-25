package com.aayus.ultima_companion

import android.Manifest
import android.annotation.SuppressLint
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.net.Uri
import android.os.Environment
import android.os.PowerManager
import android.provider.MediaStore
import android.provider.Settings
import android.service.notification.NotificationListenerService
import android.telecom.TelecomManager
import android.view.KeyEvent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

object PhoneBridge {
    var notificationSink: EventChannel.EventSink? = null
        private set

    fun register(context: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "ultima_companion/phone").setMethodCallHandler { call, result ->
            when (call.method) {
                "hasNotificationAccess" -> result.success(hasNotificationAccess(context))
                "openNotificationAccessSettings" -> {
                    openNotificationAccessSettings(context)
                    result.success(null)
                }
                "endCall" -> result.success(endCall(context))
                "lookupContact" -> result.success(
                    (call.arguments as? String)?.let { ContactLookup.name(context, it) },
                )
                "mediaKey" -> {
                    pressMediaKey(context, call.arguments as? String)
                    result.success(null)
                }
                "savePhoto" -> try {
                    savePhoto(context, File(call.arguments as String))
                    result.success(null)
                } catch (e: Exception) {
                    result.error("save_photo", e.javaClass.simpleName, null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(messenger, "ultima_companion/keep_alive").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "start" -> {
                        WatchLinkService.start(context)
                        result.success(null)
                    }
                    "stop" -> {
                        WatchLinkService.stop(context)
                        result.success(null)
                    }
                    "isUnrestricted" -> result.success(isUnrestricted(context))
                    "requestUnrestricted" -> {
                        requestUnrestricted(context)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: RuntimeException) {
                result.error("keep_alive", e.javaClass.simpleName, null)
            }
        }

        EventChannel(messenger, "ultima_companion/notifications").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    notificationSink = events
                    requestListenerRebind(context)
                }

                override fun onCancel(arguments: Any?) {
                    notificationSink = null
                }
            },
        )

        EventChannel(messenger, "ultima_companion/calls").setStreamHandler(CallStateMonitor(context))
    }

    private fun isUnrestricted(context: Context): Boolean =
        context.getSystemService(PowerManager::class.java)
            .isIgnoringBatteryOptimizations(context.packageName)

    // One system prompt where the OS allows it, else the list of exempt apps.
    // Neither changes vendor "autostart" or "protected apps" lists, which have no API.
    @SuppressLint("BatteryLife")
    private fun requestUnrestricted(context: Context) {
        val prompt = Intent(
            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
            Uri.parse("package:${context.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val list = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            context.startActivity(prompt)
        } catch (_: ActivityNotFoundException) {
            context.startActivity(list)
        }
    }

    private fun listenerComponent(context: Context) =
        ComponentName(context, PhoneNotificationListener::class.java)

    private fun hasNotificationAccess(context: Context): Boolean {
        val component = listenerComponent(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            return context.getSystemService(NotificationManager::class.java)
                .isNotificationListenerAccessGranted(component)
        }
        val enabled = Settings.Secure.getString(
            context.contentResolver,
            "enabled_notification_listeners",
        ).orEmpty()
        return enabled.split(':').any { ComponentName.unflattenFromString(it) == component }
    }

    // Android does not always rebind a listener after the app is updated.
    private fun requestListenerRebind(context: Context) {
        if (hasNotificationAccess(context)) {
            NotificationListenerService.requestRebind(listenerComponent(context))
        }
    }

    private fun openNotificationAccessSettings(context: Context) {
        val list = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val detail = Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS)
                .putExtra(
                    Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                    listenerComponent(context).flattenToString(),
                )
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (detail.resolveActivity(context.packageManager) != null) {
                context.startActivity(detail)
                return
            }
        }
        context.startActivity(list)
    }

    private fun pressMediaKey(context: Context, key: String?) {
        val audio = context.getSystemService(AudioManager::class.java)
        fun volume(direction: Int) = audio.adjustStreamVolume(
            AudioManager.STREAM_MUSIC,
            direction,
            AudioManager.FLAG_SHOW_UI,
        )
        val code = when (key) {
            "volumeUp" -> return volume(AudioManager.ADJUST_RAISE)
            "volumeDown" -> return volume(AudioManager.ADJUST_LOWER)
            // The watch sends "pause" or "play" from its own idea of the state, which
            // nothing updates, so all three toggle.
            // shortcut: toggle only; send the real state when the app tracks it.
            "playPause", "play", "pause" -> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
            "previous" -> KeyEvent.KEYCODE_MEDIA_PREVIOUS
            "next" -> KeyEvent.KEYCODE_MEDIA_NEXT
            else -> return
        }
        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, code))
        audio.dispatchMediaKeyEvent(KeyEvent(KeyEvent.ACTION_UP, code))
    }

    // Android 10 and later can add to the gallery without a storage permission.
    private fun savePhoto(context: Context, source: File) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            throw IOException("Saving needs Android 10")
        }
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "ultima_${System.currentTimeMillis()}.jpg")
            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
            put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Ultima")
        }
        val resolver = context.contentResolver
        val target = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("No gallery entry")
        try {
            resolver.openOutputStream(target)?.use { out -> source.inputStream().use { it.copyTo(out) } }
                ?: throw IOException("Gallery entry is not writable")
        } catch (e: IOException) {
            resolver.delete(target, null, null)
            throw e
        }
        source.delete()
    }

    @Suppress("DEPRECATION")
    private fun endCall(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return false
        val granted = context.checkSelfPermission(Manifest.permission.ANSWER_PHONE_CALLS) ==
            PackageManager.PERMISSION_GRANTED
        if (!granted) return false
        return context.getSystemService(TelecomManager::class.java).endCall()
    }
}
