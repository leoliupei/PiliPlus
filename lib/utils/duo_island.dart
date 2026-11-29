import 'package:PiliPlus/utils/window_layout.dart';
import 'package:flutter/animation.dart' show AnimationStatus;
import 'package:flutter/services.dart' show SystemUiOverlay;

/// What the video page asks iOS to do with the Duo trailing status island.
///
/// iOS 27.1 `preferredVerticalBarBehavior = disabled` moves the status bar
/// back to the top and removes the trailing inset. `prefersStatusBarHidden`
/// then hides that top bar, which is the full-width player with no clock.
/// Hiding the status bar alone leaves the empty side column.
enum DuoIslandRequest {
  /// System default. Cover and inner landscape keep the vertical bar.
  automatic,

  /// Video page. No trailing island and no top status bar.
  collapsed,
}

DuoIslandRequest duoIslandRequest({required bool videoPageVisible}) =>
    videoPageVisible ? .collapsed : .automatic;

/// Collapse the vertical bar only on an iPhone Duo window.
///
/// The video page calls this for every platform. A normal iPhone, iPad, or
/// Android phone does not match [duoDisplay], so the status bar and insets
/// stay as they were.
bool shouldCollapseDuoIsland({
  required bool ios,
  required double width,
  required double height,
}) {
  if (!ios) return false;
  return duoDisplay(width: width, height: height) != null;
}

/// Home indicator stays. The status bar does not. Fullscreen uses
/// immersiveSticky, which also hides the home indicator.
const List<SystemUiOverlay> collapsedVideoOverlays = [SystemUiOverlay.bottom];

/// Taller than a status bar or a top sensor housing. iPhone notches and the
/// Dynamic Island stay under this. The Duo column, once moved to the top,
/// is larger.
const double kNormalTopInset = 70;

/// Top spacer for the video page.
///
/// `preferredVerticalBarBehavior = disabled` moves the trailing column to
/// the top safe area. Hiding the status bar removes the clock and leaves
/// that inset behind, so the page would keep an empty band above the
/// toolbar. A normal top inset is kept. The oversized band is not.
double videoPageTopInset({
  required bool islandCollapsed,
  required double viewPaddingTop,
}) {
  if (islandCollapsed && viewPaddingTop > kNormalTopInset) return 0.0;
  return viewPaddingTop;
}

/// The vertical bar is a window setting. Collapsing it while the push
/// animation is still running also widens the page underneath, so the home
/// page jumps to full width. Wait until this route has finished entering
/// and nothing else covers it.
bool duoIslandRouteSettled({
  required AnimationStatus? entering,
  required AnimationStatus? coveredByNext,
}) {
  final entered = entering == null || entering == .completed;
  final uncovered = coveredByNext == null || coveredByNext == .dismissed;
  return entered && uncovered;
}

/// Video pages can sit on top of each other. The island stays collapsed
/// until the last one leaves.
int nextDuoIslandDepth(int depth, {required bool enter}) =>
    enter ? depth + 1 : (depth > 0 ? depth - 1 : 0);

final class DuoIslandDepth {
  var depth = 0;

  bool get collapsed => depth > 0;

  void enter() {
    depth = nextDuoIslandDepth(depth, enter: true);
  }

  void leave() {
    depth = nextDuoIslandDepth(depth, enter: false);
  }
}
