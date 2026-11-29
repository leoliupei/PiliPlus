import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';
import 'package:flutter/services.dart' show DeviceOrientation;

/// How gravity sits on an open book-fold display.
///
/// Upright is the same hold as the portrait cover: the hinge is vertical and
/// the open screen is wider than tall. Turned means the user rotated the
/// open device so gravity runs along that long edge.
enum DeviceGravity { upright, turned, unknown }

DeviceGravity deviceGravityFrom(DeviceOrientation orientation) {
  return switch (orientation) {
    .landscapeLeft || .landscapeRight => DeviceGravity.turned,
    .portraitUp || .portraitDown => DeviceGravity.upright,
  };
}

/// How the current window should lock orientation.
enum WindowOrientationLock {
  /// Portrait only. A phone window, unless「横屏适配」is on.
  portrait,

  /// Both landscapes and not portrait.
  ///
  /// Opening a book fold from a phone-portrait window roughly doubles the
  /// width, so the new display is landscape while the device is still held
  /// upright. A mask that also contains portrait lets the system pick
  /// portrait on a later unfold.
  landscape,

  /// Portrait and both landscapes. A tablet that is not a book fold, and a
  /// phone that opted into rotation.
  free,
}

/// Picks the orientation mask for this window.
///
/// [bookFold] is the geometry (or a fully open hinge), not a size band and
/// not the 600pt breakpoint by itself. The unfold requests landscape even
/// when the new window is still taller than wide: that report is the open
/// display turned 90 degrees. Afterwards the hold stays landscape while
/// [gravity] is upright, and becomes portrait only after the user turns it.
WindowOrientationLock windowOrientationLock({
  required bool horizontalScreen,
  required bool isTablet,
  required bool enteringTablet,
  DeviceGravity gravity = DeviceGravity.unknown,
  bool bookFold = false,
}) {
  if (bookFold) {
    if (enteringTablet || gravity != DeviceGravity.turned) {
      return WindowOrientationLock.landscape;
    }
    return WindowOrientationLock.portrait;
  }
  if (!horizontalScreen || (isTablet && !horizontalScreen)) {
    return WindowOrientationLock.portrait;
  }
  return WindowOrientationLock.free;
}

/// The mask once an unfold has had time to settle.
///
/// A book fold stays landscape while the device is held upright. It does not
/// widen to every orientation: that mask follows portrait gravity and rotates
/// the open display 90 degrees. Anything that is not a book fold is free.
WindowOrientationLock orientationAfterUnfoldSettles({
  required bool bookFold,
  required DeviceGravity gravity,
}) {
  if (!bookFold) return WindowOrientationLock.free;
  if (gravity == DeviceGravity.turned) return WindowOrientationLock.portrait;
  return WindowOrientationLock.landscape;
}

/// Whether a window-size orientation update has to wait.
///
/// Fullscreen, and the transition that enters or leaves it, owns the
/// orientation until it finishes. [allowDuringFullScreen] is the exit path,
/// which restores the current window instead of waiting.
bool shouldDeferWindowOrientation({
  required bool isFullScreen,
  required bool fullscreenTransition,
  bool allowDuringFullScreen = false,
}) {
  if (allowDuringFullScreen) return false;
  return isFullScreen || fullscreenTransition;
}

/// Leaving fullscreen always restores the lock for the current window.
///
/// 「不改变当前方向」 only skips forcing a direction when entering fullscreen.
/// The old exit path also returned early for that mode when [explicitOrientation]
/// was false, so a fold during fullscreen kept the previous display's lock.
/// [mode] and [explicitOrientation] stay in the signature so that skip cannot
/// come back without failing the policy tests.
bool shouldRestoreWindowOrientationOnFullscreenExit({
  required FullScreenMode mode,
  required bool explicitOrientation,
}) {
  // The old exit path skipped (none, no explicit orientation). That pair
  // restores too, so a fold during fullscreen cannot keep the previous lock.
  return switch ((mode, explicitOrientation)) {
    (FullScreenMode.none, false) => true,
    (FullScreenMode.none, true) => true,
    (FullScreenMode.auto, _) => true,
    (FullScreenMode.vertical, _) => true,
    (FullScreenMode.horizontal, _) => true,
    (FullScreenMode.ratio, _) => true,
    (FullScreenMode.gravity, _) => true,
  };
}
