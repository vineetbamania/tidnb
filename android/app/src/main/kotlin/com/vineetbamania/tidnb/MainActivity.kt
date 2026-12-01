package com.vineetbamania.tidnb

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val SHARE_CHANNEL = "com.tidnb.tidnb/share_intent"
        private const val NOTIFICATION_CHANNEL = "com.tidnb.tidnb/notifications"
        private const val NOTIFICATION_PERMISSION_REQUEST_CODE = 4202
    }

    private var pendingSharedText: String? = null
    private var shareChannel: MethodChannel? = null
    private var pendingNotificationResult: MethodChannel.Result? = null
    private var pendingNotificationHour: Int = 21
    private var pendingNotificationMinute: Int = 30

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        extractSharedText(intent)?.let { pendingSharedText = it }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val shared = extractSharedText(intent)
        if (!shared.isNullOrBlank()) {
            if (shareChannel != null) {
                shareChannel?.invokeMethod("onSharedText", shared)
            } else {
                pendingSharedText = shared
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        shareChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHARE_CHANNEL
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "consumeInitialSharedText") {
                    val value = pendingSharedText
                    pendingSharedText = null
                    result.success(value)
                } else {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NOTIFICATION_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleDailyCheckIn" -> {
                    val hour = (call.argument<Int>("hour") ?: 21).coerceIn(0, 23)
                    val minute = (call.argument<Int>("minute") ?: 30).coerceIn(0, 59)
                    val requestPermission = call.argument<Boolean>("requestPermission") ?: true
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                    ) {
                        if (!requestPermission) {
                            DailyCheckInScheduler.saveAndCancel(this)
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        pendingNotificationResult?.success(false)
                        pendingNotificationResult = result
                        pendingNotificationHour = hour
                        pendingNotificationMinute = minute
                        requestPermissions(
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            NOTIFICATION_PERMISSION_REQUEST_CODE
                        )
                    } else {
                        DailyCheckInScheduler.saveAndSchedule(this, hour, minute)
                        result.success(true)
                    }
                }
                "cancelDailyCheckIn" -> {
                    DailyCheckInScheduler.saveAndCancel(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFICATION_PERMISSION_REQUEST_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            val callback = pendingNotificationResult
            pendingNotificationResult = null
            if (granted) {
                DailyCheckInScheduler.saveAndSchedule(
                    this,
                    pendingNotificationHour,
                    pendingNotificationMinute
                )
            } else {
                DailyCheckInScheduler.saveAndCancel(this)
            }
            callback?.success(granted)
        }
    }

    private fun extractSharedText(intent: Intent?): String? {
        if (intent?.action == Intent.ACTION_SEND &&
            intent.type?.startsWith("text/plain") == true
        ) {
            return intent.getStringExtra(Intent.EXTRA_TEXT)
        }
        return null
    }
}
