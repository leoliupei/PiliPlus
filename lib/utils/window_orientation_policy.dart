import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';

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
