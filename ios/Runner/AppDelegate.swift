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

/// Root view controller so the video page can opt out of the Duo vertical bar.
///
/// `preferredVerticalBarBehavior` is read from the window's root. Flutter's
/// own controller does not implement it, and a category cannot reliably
/// override it. A subclass still satisfies Flutter's `FlutterViewController`
/// scene check.
@objc(PiliFlutterViewController)
final class PiliFlutterViewController: FlutterViewController {
  static var collapseVerticalBar = false
  private var adjustingSafeArea = false

  @available(iOS 27.1, *)
  override var preferredVerticalBarBehavior: UIVerticalBarBehavior {
    Self.collapseVerticalBar ? .disabled : .automatic
  }

  /// The disabled vertical bar comes back as a top safe-area inset. Hiding
  /// the status bar does not clear it, which leaves an empty band above the
  /// video toolbar. A normal status bar or sensor housing stays. Anything
  /// taller is that band, and is cancelled while the island is collapsed.
  func applyCollapsedSafeArea() {
    let systemTop = view.safeAreaInsets.top - additionalSafeAreaInsets.top
    let target: CGFloat = Self.collapseVerticalBar && systemTop > 70 ? -systemTop : 0
    guard additionalSafeAreaInsets.top != target else { return }
    additionalSafeAreaInsets.top = target
  }

  override func viewSafeAreaInsetsDidChange() {
    if !adjustingSafeArea {
      adjustingSafeArea = true
      applyCollapsedSafeArea()
      adjustingSafeArea = false
    }
    super.viewSafeAreaInsetsDidChange()
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    guard #available(iOS 27.1, *) else { return }
    let interaction = UIHingeInteraction { _, update in
      DuoOrientation.publishHinge(update.hinge?.status == .fullyOpen)
    }
    view.addInteraction(interaction)
  }
}

/// Asks UIKit for a landscape or portrait window again.
///
/// Flutter skips `requestGeometryUpdate` when the orientation mask is
/// unchanged. The cover opens into a landscape inner display while gravity
/// is still portrait, so a dropped request has to be sent again without
/// adding portrait to the mask.
final class DuoOrientation: NSObject, FlutterPlugin {
  private static var channel: FlutterMethodChannel?
  /// Fully open hinge. Hardware with no hinge, and a closed cover, stay false.
  static var hingeFullyOpen = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.example.piliplus/duo_orientation",
      binaryMessenger: registrar.messenger()
    )
    Self.channel = channel
    let instance = DuoOrientation()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  static func publishHinge(_ open: Bool) {
    hingeFullyOpen = open
    channel?.invokeMethod("hinge", arguments: open)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "collapseIsland":
      PiliFlutterViewController.collapseVerticalBar = true
      Self.updateVerticalBar()
      result(nil)
      return
    case "restoreIsland":
      PiliFlutterViewController.collapseVerticalBar = false
      Self.updateVerticalBar()
      result(nil)
      return
    case "verticalBarEdge":
      result(Self.verticalBarEdge())
      return
    case "hingeFullyOpen":
      result(Self.hingeFullyOpen)
      return
    default:
      break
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

  /// `verticalBarEdge` is leading or trailing only where the system places a
  /// vertical bar. Unspecified covers a normal iPhone, an iPad, and iOS
  /// before 27.1, which has no such API.
  private static func verticalBarEdge() -> String {
    guard #available(iOS 27.1, *) else { return "unspecified" }
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    for scene in scenes {
      let edge = scene.keyWindow?.rootViewController?.traitCollection.verticalBarEdge
        ?? .unspecified
      switch edge {
      case .leading:
        return "leading"
      case .trailing:
        return "trailing"
      default:
        break
      }
    }
    return "unspecified"
  }

  /// iOS 27.1 removes the side status column when this returns `.disabled`.
  /// Hiding the status bar does not; that only clears the clock and leaves
  /// the empty column. Below 27.1 there is no vertical bar to collapse.
  private static func updateVerticalBar() {
    guard #available(iOS 27.1, *) else { return }
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    for scene in scenes {
      let controller = scene.keyWindow?.rootViewController
      (controller as? PiliFlutterViewController)?.applyCollapsedSafeArea()
      controller?.setNeedsUpdateOfVerticalBarConfiguration()
    }
  }
}
