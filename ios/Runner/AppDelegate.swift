import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    application.applicationSupportsShakeToEdit = false // Disable shake to undo
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PipPlugin") {
      PipPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DuoOrientation") {
      DuoOrientation.register(with: registrar)
    }
  }
}

/// Asks UIKit for a landscape or portrait window again.
///
/// Flutter skips `requestGeometryUpdate` when the orientation mask is
/// unchanged. The cover opens into a landscape inner display while gravity
/// is still portrait, so a dropped request has to be sent again without
/// adding portrait to the mask.
final class DuoOrientation: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.example.piliplus/duo_orientation",
      binaryMessenger: registrar.messenger()
    )
    let instance = DuoOrientation()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let mask: UIInterfaceOrientationMask
    switch call.method {
    case "landscape":
      mask = .landscape
    case "portrait":
      mask = .portrait
    default:
      result(FlutterMethodNotImplemented)
      return
    }
    guard #available(iOS 16.0, *) else {
      result(nil)
      return
    }
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let preferences = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)
    for scene in scenes {
      scene.requestGeometryUpdate(preferences) { error in
        NSLog(
          "PiliPlus duo orientation %@: %@",
          call.method,
          error.localizedDescription
        )
      }
      scene.keyWindow?.rootViewController?
        .setNeedsUpdateOfSupportedInterfaceOrientations()
    }
    result(nil)
  }
}
