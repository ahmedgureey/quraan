package com.example.hanuunkaquraanka

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private var backupResult: MethodChannel.Result? = null
    private var backupBytes: ByteArray? = null
    private var backupLimit = 0
    private var reminderCall: MethodCall? = null
    private var reminderResult: MethodChannel.Result? = null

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
        // Counterpart of lib/data/services/contact_service.dart. Only these two
        // kinds of address can be opened, never a web page.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanuunkaquraanka/contact")
            .setMethodCallHandler { call, result ->
                val to = call.arguments as? String ?: ""
                val intents = when (call.method) {
                    "whatsapp" -> listOf(
                        Intent(Intent.ACTION_VIEW, Uri.parse("whatsapp://send?phone=" + Uri.encode(to))),
                    )
                    "email" -> {
                        val mail = Intent(Intent.ACTION_SENDTO, Uri.fromParts("mailto", to, null))
                        listOf(Intent(mail).setPackage("com.google.android.gm"), mail)
                    }
                    else -> emptyList()
                }
                when {
                    intents.isEmpty() -> result.notImplemented()
                    intents.any(::opens) -> result.success(null)
                    else -> result.error("no_app", null, null)
                }
            }
        // Counterpart of lib/data/services/reminder_service.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanuunkaquraanka/reminder")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "schedule" -> when {
                        reminderResult != null -> result.error("busy", null, null)
                        Reminders.allowed(this) ||
                            call.argument<Boolean>("ask") != true ||
                            Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ->
                            scheduleReminder(call, result)
                        else -> {
                            reminderCall = call
                            reminderResult = result
                            requestPermissions(
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                ALLOW_REMINDER,
                            )
                        }
                    }
                    "cancel" -> {
                        Reminders.cancel(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Counterpart of lib/data/services/backup_file_service.dart. The
        // system's file screen gives access to the one file the reader picks,
        // so no storage permission is needed.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hanuunkaquraanka/backup")
            .setMethodCallHandler { call, result ->
                when {
                    call.method != "save" && call.method != "open" -> result.notImplemented()
                    backupResult != null -> result.error("busy", null, null)
                    call.method == "save" -> {
                        backupBytes = call.argument<ByteArray>("bytes")
                        pickBackup(
                            Intent(Intent.ACTION_CREATE_DOCUMENT)
                                .setType("application/json")
                                .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")),
                            SAVE_BACKUP,
                            result,
                        )
                    }
                    else -> {
                        backupLimit = call.arguments as? Int ?: 0
                        // Any type: many file apps do not know .json. The app
                        // checks the content itself.
                        pickBackup(
                            Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*"),
                            OPEN_BACKUP,
                            result,
                        )
                    }
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != ALLOW_REMINDER) return
        val call = reminderCall ?: return
        val result = reminderResult ?: return
        reminderCall = null
        reminderResult = null
        scheduleReminder(call, result)
    }

    /** Answers whether notifications are allowed; without that nothing stays scheduled. */
    private fun scheduleReminder(call: MethodCall, result: MethodChannel.Result) {
        if (!Reminders.allowed(this)) {
            Reminders.cancel(this)
            result.success(false)
            return
        }
        Reminders.save(
            this,
            call.argument<Int>("minutes")!!,
            call.argument<List<String>>("titles")!!,
            call.argument<List<String>>("bodies")!!,
            call.argument<String>("channelName")!!,
        )
        result.success(true)
    }

    private fun opens(intent: Intent): Boolean =
        try {
            startActivity(intent)
            true
        } catch (e: RuntimeException) {
            false // no such app on this device
        }

    private fun pickBackup(intent: Intent, code: Int, result: MethodChannel.Result) {
        intent.addCategory(Intent.CATEGORY_OPENABLE).putExtra(Intent.EXTRA_LOCAL_ONLY, true)
        backupResult = result
        try {
            startActivityForResult(intent, code)
        } catch (e: RuntimeException) {
            backupResult = null
            backupBytes = null
            result.error("no_file_screen", null, null)
        }
    }

    @Deprecated("FlutterActivity has no newer way")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE_BACKUP && requestCode != OPEN_BACKUP) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = backupResult
        val bytes = backupBytes
        backupResult = null
        backupBytes = null
        val uri = data?.data
        if (result == null) return
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(if (requestCode == SAVE_BACKUP) false else null)
            return
        }
        thread {
            try {
                val value: Any =
                    if (requestCode == SAVE_BACKUP) {
                        writeBackup(uri, bytes!!)
                        true
                    } else {
                        readBackup(uri, backupLimit)
                    }
                runOnUiThread { result.success(value) }
            } catch (e: BackupTooLarge) {
                runOnUiThread { result.error("too_large", null, null) }
            } catch (e: Exception) {
                runOnUiThread { result.error("file_failed", null, null) }
            }
        }
    }

    private fun writeBackup(uri: Uri, bytes: ByteArray) {
        // "wt": an older, longer backup must not show through at the end.
        contentResolver.openOutputStream(uri, "wt")!!.use { it.write(bytes) }
    }

    private fun readBackup(uri: Uri, limit: Int): ByteArray {
        contentResolver.openInputStream(uri)!!.use { input ->
            val out = ByteArrayOutputStream()
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val n = input.read(buffer)
                if (n < 0) return out.toByteArray()
                if (out.size() + n > limit) throw BackupTooLarge()
                out.write(buffer, 0, n)
            }
        }
    }

    private class BackupTooLarge : Exception()

    private companion object {
        const val SAVE_BACKUP = 4101
        const val OPEN_BACKUP = 4102
        const val ALLOW_REMINDER = 4103
    }
}
