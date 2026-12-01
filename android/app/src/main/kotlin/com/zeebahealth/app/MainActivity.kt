package com.zeebahealth.app

import android.os.Build
import android.speech.SpeechRecognizer
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity, not FlutterActivity: local_auth (app lock) shows the system biometric prompt,
// which needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Small native answers the Flutter plugins don't give (lib/utils/platform/dictation.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.zeebahealth.app/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Voice notes are offered only where speech can be recognised on the phone itself, so no
                    // audio ever goes to a server. Android 12+ only (same as expo-speech-recognition).
                    "supportsOnDeviceRecognition" -> result.success(
                        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                            SpeechRecognizer.isOnDeviceRecognitionAvailable(this)
                    )
                    // The RN build's reminders were scheduled through Expo's own receivers, which are not in
                    // this build, so there is nothing to remove on Android.
                    "removeLegacyNotifications" -> result.success(null)
                    else -> result.notImplemented()
                }
            }
    }
}
