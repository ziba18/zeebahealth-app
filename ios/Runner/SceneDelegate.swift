import Flutter
import UIKit

/// The home-screen widget's buttons (ios/ZeebaWidget): each opens `zeebahealth://widget/<action>` with
/// action = pain | note | bleeding. The action is held here until the app takes it
/// (lib/utils/platform/quick_actions.dart), because the tap can arrive before Flutter is up.
enum WidgetActions {
  static var pending: String?
  static var channel: FlutterMethodChannel?

  /// True when [url] is one of the widget's: it is kept, and never handed on as a page to open.
  static func take(_ url: URL) -> Bool {
    guard url.scheme == "zeebahealth", url.host == "widget" else { return false }
    let action = url.lastPathComponent
    if ["pain", "note", "bleeding"].contains(action) {
      pending = action
      // The app was already open: tell it there is something to take.
      channel?.invokeMethod("widgetAction", arguments: nil)
    }
    return true
  }
}

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    // Opened cold by a widget button.
    for context in connectionOptions.urlContexts { _ = WidgetActions.take(context.url) }
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    // Everything that is not the widget's (Google sign-in's return, for one) goes on as before.
    let others = URLContexts.filter { !WidgetActions.take($0.url) }
    if !others.isEmpty { super.scene(scene, openURLContexts: others) }
  }
}
