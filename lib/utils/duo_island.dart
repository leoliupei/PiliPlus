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

/// Home indicator stays. The status bar does not. Fullscreen uses
/// immersiveSticky, which also hides the home indicator.
const List<SystemUiOverlay> collapsedVideoOverlays = [SystemUiOverlay.bottom];

/// Top spacer for the video page.
///
/// `preferredVerticalBarBehavior = disabled` moves the trailing column to
/// the top safe area. Hiding the status bar removes the clock and leaves
/// that inset behind, so the page would keep an empty band above the
/// toolbar. The status bar is hidden in the collapsed state, and the
/// outer display has no top camera, so the band is not a real inset.
double videoPageTopInset({
  required bool islandCollapsed,
  required double viewPaddingTop,
}) => islandCollapsed ? 0.0 : viewPaddingTop;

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
