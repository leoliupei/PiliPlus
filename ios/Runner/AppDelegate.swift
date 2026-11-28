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
    if call.method == "occlusionInsets" {
      result(Self.occlusionRects())
      return
    }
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

  /// Status-bar frame and active occlusion regions, in root-view points.
  ///
  /// Each item is `[x, y, width, height]`. The safe area often misses the Duo
  /// status island, which sits on the camera edge and covers the player title
  /// and the related-video column. The hinge is a division region and is not
  /// included.
  private static func occlusionRects() -> [[NSNumber]] {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
    guard let scene,
      let window = scene.windows.first(where: { $0.isKeyWindow }) ?? scene.windows.first,
      let view = window.rootViewController?.view
    else {
      return []
    }

    var rects: [[NSNumber]] = []
    func append(_ rect: CGRect) {
      guard rect.width > 0, rect.height > 0 else { return }
      rects.append([
        NSNumber(value: Double(rect.origin.x)),
        NSNumber(value: Double(rect.origin.y)),
        NSNumber(value: Double(rect.size.width)),
        NSNumber(value: Double(rect.size.height)),
      ])
    }

    if let bar = scene.statusBarManager, !bar.isStatusBarHidden {
      let inWindow = window.convert(bar.statusBarFrame, from: nil)
      append(view.convert(inWindow, from: window))
    }
    if #available(iOS 27.1, *) {
      for region in view.reservedRegions(kind: .occlusion) {
        append(region.frame)
      }
    }

    let line = String(
      format: "PiliPlus occlusion safe=%@ bounds=%@ rects=%@",
      NSCoder.string(for: view.safeAreaInsets),
      NSCoder.string(for: view.bounds),
      rects.description
    )
    if line != lastOcclusionLog {
      lastOcclusionLog = line
      NSLog("%@", line)
    }
    return rects
  }

  private static var lastOcclusionLog = ""
}
