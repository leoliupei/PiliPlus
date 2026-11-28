import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';

/// How the current window should lock orientation.
enum WindowOrientationLock {
  /// Portrait only. Used for the phone cover and while an unfold is in flight.
  portrait,

  /// Portrait and both landscapes. Used for a phone that opted into rotation,
  /// and for a tablet window that is already landscape.
  free,
}

/// Picks the orientation mask for this window.
///
/// Unfolding into the tablet-sized inner display must stay portrait for this
/// call. On iOS 16 and later, switching the mask to every orientation asks
/// UIKit to pick a new geometry. During the second unfold that pick is
/// landscape, which rotates the inner display 90 degrees. A tablet window
/// that is already open keeps the free mask, so an iPad can still rotate and
/// leaving fullscreen still restores the window mask.
WindowOrientationLock windowOrientationLock({
  required bool horizontalScreen,
  required bool isTablet,
  required bool enteringTablet,
}) {
  if (!horizontalScreen) return WindowOrientationLock.portrait;
  if (isTablet && enteringTablet) return WindowOrientationLock.portrait;
  return WindowOrientationLock.free;
}

/// The inner display arrived landscape during an unfold.
///
/// Portrait may already be the mask, so setting it again does not ask UIKit
/// to correct the geometry. The caller has to change the mask and set
/// portrait again.
bool unfoldNeedsPortraitCorrection({
  required bool enteringTablet,
  required double width,
  required double height,
}) {
  return enteringTablet && width > height;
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
