import Flutter
import UIKit
import FirebaseAuth
import FirebaseCore

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Phone auth on iOS checks the app with a silent APNs push. firebase_messaging
    // registers for that token during launch, and firebase_auth only stashes the
    // token (ensureAPNSTokenSetting is never called). If Auth is not configured
    // yet, the token is dropped and every OTP check fails with
    // invalid-app-credential, whose message is "Invalid token."
    if FirebaseApp.app() == nil {
      FirebaseApp.configure()
    }
    GeneratedPluginRegistrant.register(with: self)
    application.registerForRemoteNotifications()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    // .unknown follows the provisioning profile: sandbox for debug, production
    // for TestFlight and the App Store. A sandbox token on a TestFlight build
    // is rejected as "Invalid token."
    if FirebaseApp.app() != nil {
      Auth.auth().setAPNSToken(deviceToken, type: .unknown)
    }
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) -> Bool {
    // firebase_messaging does not forward this push to Auth (its Auth import
    // is compiled out). The silent phone-auth notification has to reach Auth
    // or the SMS session is rejected when the code is submitted.
    if FirebaseApp.app() != nil, Auth.auth().canHandleNotification(userInfo) {
      completionHandler(.noData)
      return true
    }
    let handled = super.application(
      application,
      didReceiveRemoteNotification: userInfo,
      fetchCompletionHandler: completionHandler
    )
    if !handled {
      completionHandler(.noData)
    }
    return handled
  }

  override func application(
    _ application: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    // reCAPTCHA fallback when the silent push cannot complete.
    if FirebaseApp.app() != nil, Auth.auth().canHandle(url) {
      return true
    }
    return super.application(application, open: url, options: options)
  }
}
