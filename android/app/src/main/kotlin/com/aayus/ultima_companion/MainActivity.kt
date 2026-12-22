package com.aayus.ultima_companion

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine =
        AppEngine.obtain(context.applicationContext)

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
