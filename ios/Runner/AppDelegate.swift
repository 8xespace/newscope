import Flutter
import UIKit
import AudioToolbox

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var vibrationTimer: Timer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "newscope/device",
        binaryMessenger: controller.binaryMessenger
      )

      channel.setMethodCallHandler { [weak self] call, result in
        guard call.method == "vibrate" else {
          result(FlutterMethodNotImplemented)
          return
        }

        let args = call.arguments as? [String: Any]
        let durationMs = args?["durationMs"] as? Int ?? 2000
        self?.vibrate(durationMs: durationMs)
        result(nil)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func vibrate(durationMs: Int) {
    vibrationTimer?.invalidate()

    let interval = 0.42
    let end = Date().addingTimeInterval(TimeInterval(durationMs) / 1000.0)
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)

    vibrationTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
      if Date() >= end {
        timer.invalidate()
        return
      }

      AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
  }
}
