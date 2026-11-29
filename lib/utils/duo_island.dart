import 'package:flutter/animation.dart' show AnimationStatus;
import 'package:flutter/services.dart' show SystemUiOverlay;

/// What the video page asks iOS to do with a vertical status bar.
///
/// iOS 27.1 `preferredVerticalBarBehavior = disabled` moves that bar back to
/// the top and removes the trailing inset. `prefersStatusBarHidden` then
/// hides that top bar. Hiding the status bar alone leaves the empty side
/// column. Windows with no vertical bar stay on [DuoIslandRequest.automatic].
enum DuoIslandRequest {
  /// System default.
  automatic,

  /// Video page, once a vertical bar is actually present.
  collapsed,
}

DuoIslandRequest duoIslandRequest({required bool videoPageVisible}) =>
    videoPageVisible ? .collapsed : .automatic;

/// Where iOS 27.1 places the vertical bar, from `UITraitCollection.verticalBarEdge`.
///
/// [VerticalBarEdge.unspecified] is a window where the system never places
/// one: a normal iPhone, an iPad, Android, or an OS without the API.
enum VerticalBarEdge { unspecified, leading, trailing }

VerticalBarEdge verticalBarEdgeFrom(String? name) => switch (name) {
  'leading' => VerticalBarEdge.leading,
  'trailing' => VerticalBarEdge.trailing,
  _ => VerticalBarEdge.unspecified,
};

/// Collapse the vertical bar only when this window actually has one.
///
/// The video page asks on every platform. The native query returns
/// [VerticalBarEdge.unspecified] when the API is missing or the trait is
/// unspecified, and the caller then leaves the status bar and insets alone.
bool shouldCollapseVerticalBar(VerticalBarEdge edge) =>
    edge == VerticalBarEdge.leading || edge == VerticalBarEdge.trailing;

/// Home indicator stays. The status bar does not. Fullscreen uses
/// immersiveSticky, which also hides the home indicator.
const List<SystemUiOverlay> collapsedVideoOverlays = [SystemUiOverlay.bottom];

/// Taller than a status bar or a top sensor housing. iPhone notches and the
/// Dynamic Island stay under this. A vertical bar moved onto the top is taller.
const double kNormalTopInset = 70;

/// Top spacer for the video page.
///
/// Disabling the vertical bar moves it into the top safe area. Hiding the
/// status bar removes the clock and leaves that inset behind. [islandCollapsed]
/// is true only after that opt-out, so a large top inset on any other window
/// is kept, and a normal notch or Dynamic Island height is kept too.
double videoPageTopInset({
  required bool islandCollapsed,
  required double viewPaddingTop,
}) {
  if (islandCollapsed && viewPaddingTop > kNormalTopInset) return 0.0;
  return viewPaddingTop;
}

/// The vertical bar is a window setting. Collapsing it while the push
/// animation is still running also widens the page underneath. Wait until
/// this route has finished entering and nothing else covers it.
bool duoIslandRouteSettled({
  required AnimationStatus? entering,
  required AnimationStatus? coveredByNext,
}) {
  final entered = entering == null || entering == .completed;
  final uncovered = coveredByNext == null || coveredByNext == .dismissed;
  return entered && uncovered;
}

/// Video pages can sit on top of each other. The bar stays collapsed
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
