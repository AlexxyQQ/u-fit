package com.aayus.ultima_companion

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine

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
}
