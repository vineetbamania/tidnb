import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let notificationChannelName = "com.tidnb.tidnb/notifications"
  private let shareChannelName = "com.tidnb.tidnb/share_intent"
  private let appGroupId = "group.com.tidnb.tidnb"
  private let pendingSharedKey = "pendingSharedUrgeUrl"
  private let checkInRequestId = "tidnb_daily_checkin"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()

    let notificationChannel = FlutterMethodChannel(
      name: notificationChannelName,
      binaryMessenger: messenger
    )
    notificationChannel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(nil)
        return
      }
      switch call.method {
      case "scheduleDailyCheckIn":
        let args = call.arguments as? [String: Any]
        let hour = min(max(args?["hour"] as? Int ?? 21, 0), 23)
        let minute = min(max(args?["minute"] as? Int ?? 30, 0), 59)
        let requestPermission = (args?["requestPermission"] as? Bool) ?? true
        self.scheduleDailyCheckIn(
          hour: hour,
          minute: minute,
          requestPermission: requestPermission
        ) { granted in
          DispatchQueue.main.async {
            result(granted)
          }
        }
      case "cancelDailyCheckIn":
        UNUserNotificationCenter.current().removePendingNotificationRequests(
          withIdentifiers: [self.checkInRequestId]
        )
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    let shareChannel = FlutterMethodChannel(
      name: shareChannelName,
      binaryMessenger: messenger
    )
    shareChannel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(nil)
        return
      }
      if call.method == "consumeInitialSharedText" {
        result(self.consumePendingSharedUrl())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func consumePendingSharedUrl() -> String? {
    guard let defaults = UserDefaults(suiteName: appGroupId) else {
      return nil
    }
    let value = defaults.string(forKey: pendingSharedKey)
    if value != nil {
      defaults.removeObject(forKey: pendingSharedKey)
    }
    return value
  }

  private func scheduleDailyCheckIn(
    hour: Int,
    minute: Int,
    requestPermission: Bool,
    completion: @escaping (Bool) -> Void
  ) {
    let center = UNUserNotificationCenter.current()

    let scheduleRequest: () -> Void = {
      center.removePendingNotificationRequests(withIdentifiers: [self.checkInRequestId])

      let content = UNMutableNotificationContent()
      content.title = "TIDNB • Daily Restraint Check-In"
      content.body = "Log today's Clean Day and inspect active cooling-off vaults."
      content.sound = .default

      var dateComponents = DateComponents()
      dateComponents.hour = hour
      dateComponents.minute = minute

      let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
      let request = UNNotificationRequest(
        identifier: self.checkInRequestId,
        content: content,
        trigger: trigger
      )
      center.add(request) { error in
        completion(error == nil)
      }
    }

    center.getNotificationSettings { settings in
      switch settings.authorizationStatus {
      case .authorized, .provisional, .ephemeral:
        scheduleRequest()
      case .notDetermined:
        guard requestPermission else {
          center.removePendingNotificationRequests(withIdentifiers: [self.checkInRequestId])
          completion(false)
          return
        }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
          guard granted else {
            center.removePendingNotificationRequests(withIdentifiers: [self.checkInRequestId])
            completion(false)
            return
          }
          scheduleRequest()
        }
      default:
        center.removePendingNotificationRequests(withIdentifiers: [self.checkInRequestId])
        completion(false)
      }
    }
  }
}
