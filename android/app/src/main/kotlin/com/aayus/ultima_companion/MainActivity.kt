package com.aayus.ultima_companion

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        HealthConnectBridge.attachActivity(this)
    }

    override fun onResume() {
        super.onResume()
        HealthConnectBridge.attachActivity(this)
    }

    override fun onDestroy() {
        HealthConnectBridge.detachActivity(this)
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (HealthConnectBridge.onActivityResult(requestCode, resultCode, data)) {
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine =
        AppEngine.obtain(context.applicationContext)

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
