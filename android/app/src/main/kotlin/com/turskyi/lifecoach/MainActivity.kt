package com.turskyi.lifecoach

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val widgetChannelName = "com.turskyi.lifecoach/question_widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncLanguage" -> {
                        val code = call.arguments as? String
                        if (code == null) {
                            result.error("invalid_language", "Expected language code en or uk.", null)
                        } else {
                            QuestionWidgetState.setLanguage(applicationContext, code)
                            LifeCoachQuestionWidget.updateAll(applicationContext)
                            result.success(null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        try {
            super.onActivityResult(requestCode, resultCode, data)
        } catch (e: Exception) {
            if (e.message?.contains("Reply already submitted") == true ||
                e.cause?.message?.contains("Reply already submitted") == true
            ) {
                // Flutter's ProcessText plugin can deliver a duplicate reply on Android.
            } else {
                throw e
            }
        }
    }
}
