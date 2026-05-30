package com.shirthik.vaultflow

import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.HashMap

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.shirthik.vaultflow/notifications"

    companion object {
        private var activeEngine: FlutterEngine? = null
        private val mainHandler = Handler(Looper.getMainLooper())
        
        fun sendNotification(title: String, body: String, packageName: String) {
            val engine = activeEngine ?: return
            
            // Always dispatch onto main thread — MethodChannel requires it
            mainHandler.post {
                try {
                    val channel = MethodChannel(engine.dartExecutor.binaryMessenger, "com.shirthik.vaultflow/notifications")
                    val arguments = HashMap<String, String>()
                    arguments["title"] = title
                    arguments["body"] = body
                    arguments["packageName"] = packageName
                    
                    channel.invokeMethod("onNotificationReceived", arguments)
                } catch (e: Exception) {
                    // Suppress errors when Flutter engine is shutting down
                }
            }
        }
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        activeEngine = flutterEngine

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isListenerEnabled" -> {
                    result.success(isNotificationServiceEnabled())
                }
                "openListenerSettings" -> {
                    try {
                        startActivity(Intent("android.settings.ACTION_NOTIFICATION_LISTENER_SETTINGS"))
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("SETTINGS_ERROR", "Could not open notification settings", e.message)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        if (activeEngine == flutterEngine) {
            activeEngine = null
        }
    }

    private fun isNotificationServiceEnabled(): Boolean {
        val pkgName = packageName
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
        if (flat != null && flat.isNotEmpty()) {
            val names = flat.split(":")
            for (name in names) {
                if (name.contains(pkgName)) {
                    return true
                }
            }
        }
        return false
    }
}
