package com.zeebahealth.app

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.speech.SpeechRecognizer
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity, not FlutterActivity: local_auth (app lock) shows the system biometric prompt,
// which needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    // The home-screen widget's button she tapped ("pain" | "note" | "bleeding"), until the app has taken it
    // (lib/utils/platform/quick_actions.dart). Held here because the tap can arrive before Flutter is up.
    private var widgetAction: String? = null
    private var native: MethodChannel? = null

    private fun takeFrom(intent: Intent?) {
        val action = intent?.getStringExtra(ReminderWidgetProvider.EXTRA_ACTION) ?: return
        // Once only: the same intent comes back when Android rebuilds the activity.
        intent.removeExtra(ReminderWidgetProvider.EXTRA_ACTION)
        widgetAction = action
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        takeFrom(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeFrom(intent)
        // The app was already open: tell it there is something to take.
        if (widgetAction != null) native?.invokeMethod("widgetAction", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Small native answers the Flutter plugins don't give (lib/utils/platform/dictation.dart).
        native = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.zeebahealth.app/native")
        native?.setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeWidgetAction" -> {
                        result.success(widgetAction)
                        widgetAction = null
                    }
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
