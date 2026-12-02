import UIKit
import Flutter
import countly_flutter

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    wipeAppDataForPatrolTest()
    // For push notification received and action callbacks
    CountlyFlutterPlugin.startObservingNotifications()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Deletes the app's stored data when Patrol launches the app for an integration test, before the SDK reads any of
  /// it, so every test starts like a fresh install. Patrol sets PATROL_APP_SERVER_PORT only on those launches.
  private func wipeAppDataForPatrolTest() {
    guard ProcessInfo.processInfo.environment["PATROL_APP_SERVER_PORT"] != nil else { return }
    if let bundleId = Bundle.main.bundleIdentifier {
      UserDefaults.standard.removePersistentDomain(forName: bundleId)
    }
    let fileManager = FileManager.default
    let searchPaths: [FileManager.SearchPathDirectory] = [
      .applicationSupportDirectory, .cachesDirectory, .documentDirectory,
    ]
    var directories = searchPaths.compactMap { fileManager.urls(for: $0, in: .userDomainMask).first }
    directories.append(fileManager.temporaryDirectory)
    for directory in directories {
      for item in (try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? [] {
        try? fileManager.removeItem(at: item)
      }
    }
  }

  /// Registers the plugins with the Flutter engine of the scene's storyboard, which exists only
  /// once the scene connects under the UIScene lifecycle.
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  func application(
    application: UIApplication,
    didReceiveRemoteNotification userInfo: [NSObject: AnyObject],
    fetchCompletionHandler completionHandler: (UIBackgroundFetchResult) -> Void
  ) {
    // print("Recived: \(userInfo)")
    CountlyFlutterPlugin.onNotification(userInfo)
    completionHandler(.newData)
  }

  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (_ options: UNNotificationPresentationOptions) -> Void
  ) {
    // Called when a notification is delivered to a foreground app.
    let userInfo: NSDictionary = notification.request.content.userInfo as NSDictionary
    // print("\(userInfo)")
    CountlyFlutterPlugin.onNotification(userInfo as? [AnyHashable: Any])
  }

  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    // Called to let your app know which action was selected by the user for a given notification.
    CountlyFlutterPlugin.onNotificationResponse(response)
    completionHandler()
  }
}
