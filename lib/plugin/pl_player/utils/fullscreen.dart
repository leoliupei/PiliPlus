import 'dart:async';
import 'dart:io' show Platform;

import 'package:PiliPlus/utils/desktop/window_controller.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/duo_island.dart';
import 'package:flutter/services.dart'
    show
        DeviceOrientation,
        MethodChannel,
        MethodCall,
        SystemChrome,
        SystemUiOverlay;

bool _isDesktopFullScreen = false;

void enterDesktopFullScreen({bool inAppFullScreen = false}) {
  if (!inAppFullScreen && !_isDesktopFullScreen) {
    WindowController.instance.window?.isFullScreen = _isDesktopFullScreen =
        true;
  }
}

void exitDesktopFullScreen() {
  if (_isDesktopFullScreen) {
    WindowController.instance.window?.isFullScreen = _isDesktopFullScreen =
        false;
  }
}

List<DeviceOrientation>? _lastOrientation;
Future<void>? _setPreferredOrientations(List<DeviceOrientation> orientations) {
  if (DeviceUtils.isChromeOS) return null;

  if (_lastOrientation == orientations) {
    return null;
  }
  _lastOrientation = orientations;
  return SystemChrome.setPreferredOrientations(orientations);
}

Future<void>? portraitUpMode() {
  return _setPreferredOrientations(const [.portraitUp]);
}

/// Both landscapes, without portrait.
///
/// Used while the cover is unfolding. The book fold is landscape; a mask
/// that also contains portrait lets UIKit pick portrait on a later unfold.
Future<void>? landscapeMode() {
  final pending = _setPreferredOrientations(const [
    .landscapeLeft,
    .landscapeRight,
  ]);
  unawaited(DuoGeometry.requestLandscape());
  return pending;
}

/// Sends the landscape geometry request even when that mask is already set.
///
/// Flutter does not ask UIKit again if the mask is unchanged, and the unfold
/// can drop the request that raced the display change.
Future<void> reassertLandscape() async {
  await _setPreferredOrientations(const [.landscapeLeft, .landscapeRight]);
  await DuoGeometry.requestLandscape();
}

Future<void>? portraitDownMode() {
  return _setPreferredOrientations(const [.portraitDown]);
}

Future<void>? landscapeLeftMode() {
  return _setPreferredOrientations(const [.landscapeLeft]);
}

Future<void>? landscapeRightMode() {
  return _setPreferredOrientations(const [.landscapeRight]);
}

Future<void>? fullMode() {
  return _setPreferredOrientations(
    const [.portraitUp, .portraitDown, .landscapeLeft, .landscapeRight],
  );
}

/// Repeats the window geometry request Flutter skips when the mask matches,
/// and reads whether this window has a vertical status bar.
abstract final class DuoGeometry {
  static const _channel = MethodChannel('com.example.piliplus/duo_orientation');
  static void Function(bool open)? _onHinge;

  static Future<void> requestLandscape() => _invoke('landscape');

  static Future<void> requestPortrait() => _invoke('portrait');

  static Future<void> collapseIsland() => _invoke('collapseIsland');

  static Future<void> restoreIsland() => _invoke('restoreIsland');

  /// `leading` or `trailing` when iOS 27.1 is placing a vertical bar.
  /// Anything else, including a missing plugin, is unspecified.
  static Future<VerticalBarEdge> verticalBarEdge() async {
    if (!Platform.isIOS) return VerticalBarEdge.unspecified;
    try {
      final name = await _channel.invokeMethod<String>('verticalBarEdge');
      return verticalBarEdgeFrom(name);
    } catch (_) {
      return VerticalBarEdge.unspecified;
    }
  }

  /// Fully open hinge. False on Android and on hardware with no hinge.
  static Future<bool> hingeFullyOpen() async {
    if (!Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>('hingeFullyOpen') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Native calls `hinge` when the hinge opens or closes. The query covers
  /// the value that arrived before this handler was set.
  static void bindHinge(void Function(bool open) onChanged) {
    _onHinge = onChanged;
    _channel.setMethodCallHandler(_onPlatformCall);
    unawaited(hingeFullyOpen().then(onChanged));
  }

  static Future<void> _onPlatformCall(MethodCall call) async {
    if (call.method == 'hinge') _onHinge?.call(call.arguments == true);
  }

  static Future<void> _invoke(String method) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>(method);
    } catch (_) {}
  }
}

final duoIslandDepth = DuoIslandDepth();

/// One video route's hold on the vertical bar.
///
/// The edge query is async. Releasing the route before it returns must not
/// decrement a hold that was never taken, and must not collapse after the
/// route has gone.
final class VerticalBarHold {
  var _cancelled = false;
  var _entered = false;

  Future<void> acquire() async {
    final edge = await DuoGeometry.verticalBarEdge();
    if (_cancelled || !shouldCollapseVerticalBar(edge)) return;
    _entered = true;
    duoIslandDepth.enter();
    await DuoGeometry.collapseIsland();
    if (_cancelled) {
      await _leave();
      return;
    }
    if (!duoIslandDepth.collapsed || !_showSystemBar) return;
    await SystemChrome.setEnabledSystemUIMode(
      .manual,
      overlays: collapsedVideoOverlays,
    );
  }

  Future<void> release() async {
    if (_cancelled) return;
    _cancelled = true;
    if (!_entered) return;
    await _leave();
  }

  Future<void> _leave() async {
    if (!_entered) return;
    _entered = false;
    duoIslandDepth.leave();
    if (duoIslandDepth.collapsed) return;
    await DuoGeometry.restoreIsland();
    _showSystemBar = true;
    await SystemChrome.setEnabledSystemUIMode(.edgeToEdge);
  }
}

bool _showSystemBar = true;
bool get showSystemBar_ => _showSystemBar;
Future<void>? hideSystemBar() {
  if (!_showSystemBar) {
    return null;
  }
  _showSystemBar = false;
  return SystemChrome.setEnabledSystemUIMode(.immersiveSticky);
}

//退出全屏显示
Future<void>? showSystemBar() {
  if (_showSystemBar) {
    return null;
  }
  _showSystemBar = true;
  if (duoIslandDepth.collapsed && Platform.isIOS) {
    return SystemChrome.setEnabledSystemUIMode(
      .manual,
      overlays: collapsedVideoOverlays,
    );
  }
  return SystemChrome.setEnabledSystemUIMode(
    Platform.isAndroid && DeviceUtils.sdkInt < 29 ? .manual : .edgeToEdge,
    overlays: SystemUiOverlay.values,
  );
}
