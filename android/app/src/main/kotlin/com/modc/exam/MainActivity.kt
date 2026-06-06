package com.modc.exam

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.modc_project/secure"

    companion object {
        var screenshotBlocked = true
        var keepScreenOn = false
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applySecurityFlags()
    }

    override fun onResume() {
        super.onResume()
        applySecurityFlags()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enableScreenshotBlock" -> {
                        screenshotBlocked = true
                        applySecurityFlags()
                        result.success(true)
                    }
                    "disableScreenshotBlock" -> {
                        screenshotBlocked = false
                        applySecurityFlags()
                        result.success(true)
                    }
                    "enableKeepScreenOn" -> {
                        keepScreenOn = true
                        applySecurityFlags()
                        result.success(true)
                    }
                    "disableKeepScreenOn" -> {
                        keepScreenOn = false
                        applySecurityFlags()
                        result.success(true)
                    }
                    "enableSecureMode" -> {
                        screenshotBlocked = true
                        keepScreenOn = true
                        applySecurityFlags()
                        result.success(true)
                    }
                    "disableSecureMode" -> {
                        keepScreenOn = false
                        applySecurityFlags()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun applySecurityFlags() {
        if (screenshotBlocked) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }

        if (keepScreenOn) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }
}
