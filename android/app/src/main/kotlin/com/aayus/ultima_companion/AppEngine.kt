package com.aayus.ultima_companion

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

// One engine per process, so Dart keeps running (and forwarding) after the
// activity is destroyed while WatchLinkService keeps the process alive.
object AppEngine {
    private var engine: FlutterEngine? = null

    fun obtain(context: Context): FlutterEngine =
        engine ?: FlutterEngine(context).also {
            PhoneBridge.register(context, it.dartExecutor.binaryMessenger)
            HealthConnectBridge.register(context, it.dartExecutor.binaryMessenger)
            engine = it
        }

    // Runs main() without an activity. The service calls it when the system
    // recreates the process after a kill or a reboot, so the watch reconnects
    // and notifications are forwarded before the app is ever opened. The
    // activity later attaches to this same engine and skips its own start.
    fun ensureRunning(context: Context) {
        val running = obtain(context)
        if (!running.dartExecutor.isExecutingDart) {
            running.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        }
    }
}
