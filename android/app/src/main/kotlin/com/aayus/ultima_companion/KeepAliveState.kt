package com.aayus.ultima_companion

import android.content.Context

// Survives process death, so a reboot or an update can tell whether a watch was linked.
object KeepAliveState {
    private const val FILE = "keep_alive"
    private const val KEY_WANTED = "wanted"

    fun wanted(context: Context): Boolean =
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE).getBoolean(KEY_WANTED, false)

    fun set(context: Context, wanted: Boolean) {
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE).edit()
            .putBoolean(KEY_WANTED, wanted)
            .apply()
    }
}
