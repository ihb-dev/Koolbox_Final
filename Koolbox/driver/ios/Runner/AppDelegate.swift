import UIKit
import Flutter
import GoogleMaps
import FirebaseAuth
import FirebaseFirestore

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// iOS delivers this when the system is terminating the app (e.g. when the
  /// user force-quits from the app switcher while the app is in the foreground,
  /// or on low-memory termination). Mirrors MyTaxi's proven pattern.
  ///
  /// Limitation: if the app was already suspended when the user force-killed
  /// it, iOS will NOT call this — that's an unavoidable platform constraint.
  /// For that gap, a server-side heartbeat/timeout is the only safety net.
  override func applicationWillTerminate(_ application: UIApplication) {
    guard let uid = Auth.auth().currentUser?.uid else {
      super.applicationWillTerminate(application)
      return
    }

    let db = Firestore.firestore()
    // Keep in sync with Dart OrderStatus — these are the statuses during
    // which the driver is committed to an in-progress delivery and must
    // NOT be flipped offline automatically.
    let activeStatuses = [
      "driver_assigned",
      "driver_accepted",
      "driver_picked"
    ]

    // Ask the OS for a brief background window so our writes can flush.
    var bgTask: UIBackgroundTaskIdentifier = .invalid
    bgTask = application.beginBackgroundTask(withName: "PresenceOfflineWrite") {
      application.endBackgroundTask(bgTask)
      bgTask = .invalid
    }

    db.collection("orders")
      .whereField("driverId", isEqualTo: uid)
      .whereField("orderStatus", in: activeStatuses)
      .limit(to: 1)
      .getDocuments { snapshot, _ in
        let hasActiveOrder = (snapshot?.documents.isEmpty == false)
        if hasActiveOrder {
          application.endBackgroundTask(bgTask)
          bgTask = .invalid
          return
        }
        db.collection("driver").document(uid).updateData([
          "isOnline": false,
          "status": "free"
        ]) { _ in
          application.endBackgroundTask(bgTask)
          bgTask = .invalid
        }
      }

    super.applicationWillTerminate(application)
  }
}
