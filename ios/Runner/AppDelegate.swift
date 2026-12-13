import Flutter
import Speech
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: lets the daily log reminder show while the app is open, and report taps.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Small native answers the Flutter plugins don't give (lib/utils/platform/dictation.dart, notifications.dart).
    let channel = FlutterMethodChannel(
      name: "com.zeebahealth.app/native", binaryMessenger: engineBridge.applicationRegistrar.messenger())
    WidgetActions.channel = channel
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "takeWidgetAction":
        // The widget button she tapped, once (SceneDelegate.swift).
        result(WidgetActions.pending)
        WidgetActions.pending = nil
      case "supportsOnDeviceRecognition":
        // Voice notes are offered only where speech is recognised on the phone itself, so no audio ever goes
        // to a server. Asks nothing of her (no permission prompt).
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        result((recognizer?.isAvailable ?? false) && (recognizer?.supportsOnDeviceRecognition ?? false))
      case "removeLegacyNotifications":
        // The RN build scheduled its reminders under string identifiers ("period-reminder", …). iOS keeps a
        // repeating reminder across an app update, so remove them by name.
        let ids = call.arguments as? [String] ?? []
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
