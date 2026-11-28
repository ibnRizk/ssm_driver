import Flutter
import GoogleMaps
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The key comes from the gitignored Flutter/Secrets.xcconfig via
    // Info.plist (GMSApiKey). Without it the SDK stays uninitialised and
    // creating any GMSMapView throws (app crash) — so Dart asks
    // `ssm_driver/maps` first and shows a placeholder instead of the map.
    let mapsConfigured = Self.provideMapsKey()
    if let registrar = self.registrar(forPlugin: "SsmMapsConfig") {
      let channel = FlutterMethodChannel(
        name: "ssm_driver/maps", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        if call.method == "isConfigured" {
          result(mapsConfigured)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
    // Lets flutter_local_notifications present notifications while the app
    // is in the foreground and report their taps. Firebase itself is set up
    // from Dart (Firebase.initializeApp reads GoogleService-Info.plist).
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// True when a real key was handed to the Maps SDK. An unexpanded
  /// `$(MAPS_API_KEY)` counts as missing.
  private static func provideMapsKey() -> Bool {
    guard
      let key = (Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String)?
        .trimmingCharacters(in: .whitespacesAndNewlines),
      !key.isEmpty, !key.hasPrefix("$(")
    else {
      NSLog("Google Maps API key missing (GMSApiKey) - maps disabled.")
      return false
    }
    return GMSServices.provideAPIKey(key)
  }
}
