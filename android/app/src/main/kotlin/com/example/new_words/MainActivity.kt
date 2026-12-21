package com.shukebeta.newwords

import android.content.Intent
import android.speech.tts.TextToSpeech
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "new_words/tts_recovery",
        ).setMethodCallHandler { call, result ->
            if (call.method != "installTtsData") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val intent = Intent(TextToSpeech.Engine.ACTION_INSTALL_TTS_DATA)
            if (intent.resolveActivity(packageManager) == null) {
                result.success(false)
                return@setMethodCallHandler
            }

            try {
                startActivity(intent)
                result.success(true)
            } catch (_: Exception) {
                result.success(false)
            }
        }
    }
}
