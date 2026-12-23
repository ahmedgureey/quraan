package com.example.hanuunkaquraanka

import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Counterpart of lib/data/services/share_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanuunkaquraanka/share")
            .setMethodCallHandler { call, result ->
                val text = call.argument<String>("text")
                if (call.method != "shareText") {
                    result.notImplemented()
                } else if (text.isNullOrEmpty()) {
                    result.error("no_text", "Nothing to share", null)
                } else {
                    val send = Intent(Intent.ACTION_SEND)
                        .setType("text/plain")
                        .putExtra(Intent.EXTRA_TEXT, text)
                        .putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("subject"))
                    try {
                        startActivity(Intent.createChooser(send, null))
                        result.success(null)
                    } catch (e: RuntimeException) {
                        // No receiving app, or the text is too large for an intent.
                        result.error("share_failed", null, null)
                    }
                }
            }
        // Counterpart of lib/data/services/screen_service.dart. A window flag
        // needs no permission and ends with this window.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanuunkaquraanka/screen")
            .setMethodCallHandler { call, result ->
                if (call.method != "keepAwake") {
                    result.notImplemented()
                } else {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
            }
    }
}
