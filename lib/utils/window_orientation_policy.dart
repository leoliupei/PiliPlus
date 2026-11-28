import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';

/// How the current window should lock orientation.
enum WindowOrientationLock {
  /// Portrait only. The phone cover, unless「横屏适配」is on.
  portrait,

  /// Both landscapes and not portrait. The unfold from the portrait cover.
  ///
  /// Opening the cover roughly doubles the width (466×678 → 951×669), so the
  /// inner display is landscape while the phone is still held upright.
  /// Asking for every orientation at that moment lets UIKit pick portrait on
  /// a later unfold, which is a 90 degree turn. A landscape mask cannot.
  landscape,

  /// Portrait and both landscapes. An already-open tablet, so the inner
  /// display can be turned to portrait, and a phone that opted into rotation.
  free,
}

/// Picks the orientation mask for this window.
///
/// [enteringTablet] is the unfold itself. The first and the second unfold
/// use the same rule. [width] and [height] are the window after that change.
/// An already-landscape inner window stays on the landscape mask for this
/// call. An unfold that came back portrait is sent to landscape as well.
WindowOrientationLock windowOrientationLock({
  required bool horizontalScreen,
  required bool isTablet,
  required bool enteringTablet,
  required double width,
  required double height,
}) {
  if (enteringTablet) {
    return WindowOrientationLock.landscape;
  }
  if (!isTablet && !horizontalScreen) return WindowOrientationLock.portrait;
  return WindowOrientationLock.free;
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
