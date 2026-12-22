package com.aayus.ultima_companion

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.telephony.TelephonyManager
import io.flutter.plugin.common.EventChannel

// Uses the PHONE_STATE broadcast because TelephonyCallback never reports the
// caller's number. With READ_CALL_LOG the system sends the broadcast twice,
// once with the number and once without, in no guaranteed order.
class CallStateMonitor(private val context: Context) : EventChannel.StreamHandler {
    private val handler = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var receiver: BroadcastReceiver? = null
    private var pendingRinging: Runnable? = null
    private var lastState: String? = null
    private var lastNumber: String? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        val phoneStateReceiver = object : BroadcastReceiver() {
            override fun onReceive(received: Context, intent: Intent) {
                if (intent.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return
                @Suppress("DEPRECATION")
                val number = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)
                onState(intent.getStringExtra(TelephonyManager.EXTRA_STATE), number)
            }
        }
        val filter = IntentFilter(TelephonyManager.ACTION_PHONE_STATE_CHANGED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Telephony is not the system uid, so the receiver must be exported.
            // PHONE_STATE is a protected broadcast: other apps cannot send it.
            context.registerReceiver(phoneStateReceiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            context.registerReceiver(phoneStateReceiver, filter)
        }
        receiver = phoneStateReceiver
    }

    override fun onCancel(arguments: Any?) {
        receiver?.let(context::unregisterReceiver)
        receiver = null
        cancelPendingRinging()
        sink = null
    }

    private fun onState(state: String?, number: String?) {
        when (state) {
            TelephonyManager.EXTRA_STATE_RINGING -> onRinging(number)
            TelephonyManager.EXTRA_STATE_OFFHOOK -> onCallState("offHook")
            TelephonyManager.EXTRA_STATE_IDLE -> onCallState("idle")
        }
    }

    private fun onRinging(number: String?) {
        if (!number.isNullOrEmpty()) {
            cancelPendingRinging()
            if (lastState != "ringing" || lastNumber != number) emit("ringing", number)
            return
        }
        if (lastState == "ringing" || pendingRinging != null) return
        if (!isGranted(Manifest.permission.READ_CALL_LOG)) {
            emit("ringing", null)
            return
        }
        val fallback = Runnable {
            pendingRinging = null
            emit("ringing", null)
        }
        pendingRinging = fallback
        handler.postDelayed(fallback, NUMBER_WAIT_MS)
    }

    private fun onCallState(state: String) {
        cancelPendingRinging()
        if (lastState != state) emit(state, null)
    }

    private fun cancelPendingRinging() {
        pendingRinging?.let(handler::removeCallbacks)
        pendingRinging = null
    }

    private fun emit(state: String, number: String?) {
        lastState = state
        lastNumber = number
        sink?.success(
            mapOf(
                "state" to state,
                "number" to number,
                "contactName" to number?.let { ContactLookup.name(context, it) },
            ),
        )
    }

    private fun isGranted(permission: String) =
        context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private companion object {
        const val NUMBER_WAIT_MS = 1000L
    }
}
