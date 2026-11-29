import 'dart:async';
import 'dart:io' show Platform;

import 'package:PiliPlus/utils/desktop/window_controller.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/duo_island.dart';
import 'package:flutter/services.dart'
    show
        DeviceOrientation,
        MethodChannel,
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

/// Repeats the window geometry request Flutter skips when the mask matches.
abstract final class DuoGeometry {
  static const _channel = MethodChannel('com.example.piliplus/duo_orientation');

  static Future<void> requestLandscape() => _invoke('landscape');

  static Future<void> requestPortrait() => _invoke('portrait');

  static Future<void> collapseIsland() => _invoke('collapseIsland');

  static Future<void> restoreIsland() => _invoke('restoreIsland');

  static Future<void> _invoke(String method) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>(method);
    } catch (_) {}
  }
}

final duoIslandDepth = DuoIslandDepth();

/// Disables the Duo vertical status bar and hides the top status bar.
///
/// A later fullscreen [hideSystemBar] still wins, because this returns
/// without touching the overlays once the status bar is already hidden.
Future<void> enterDuoVideoPage() async {
  final size = DeviceUtils.size;
  if (!shouldCollapseDuoIsland(
    ios: Platform.isIOS,
    width: size.width,
    height: size.height,
  )) {
    return;
  }
  duoIslandDepth.enter();
  await DuoGeometry.collapseIsland();
  if (!duoIslandDepth.collapsed || !_showSystemBar) return;
  await SystemChrome.setEnabledSystemUIMode(
    .manual,
    overlays: collapsedVideoOverlays,
  );
}

/// Restores the system bar when the last video page leaves.
///
/// A route pushed on top of the player should get the status bar back even
/// if fullscreen had hidden it.
Future<void> leaveDuoVideoPage() async {
  if (duoIslandDepth.depth == 0) return;
  duoIslandDepth.leave();
  if (duoIslandDepth.collapsed) return;
  await DuoGeometry.restoreIsland();
  _showSystemBar = true;
  await SystemChrome.setEnabledSystemUIMode(.edgeToEdge);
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
