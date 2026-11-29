import 'dart:math' show max, min;

/// Logical shortest side used by the existing pad layout.
///
/// Keep this aligned with [DeviceUtils.isTablet] and the `isTablet` getter
/// added in `lib/scripts/media_query.patch`.
const double kTabletShortestSide = 600;

/// iPhone Duo cover display is 1398×2034 px at 3x (466×678 pt, 5.4").
const double kIphoneDuoOuterShortestSide = 466;

/// iPhone Duo inner display is 2007×2853 px at 3x (669×951 pt, 7.6").
const double kIphoneDuoInnerShortestSide = 669;

/// Longer edge of the cover (678) and the inner display (951).
const double kIphoneDuoOuterLongestSide = 678;
const double kIphoneDuoInnerLongestSide = 951;

/// Whether a value saved by the old horizontal-screen getter was a user choice.
///
/// `true` is kept: the user turned 横屏适配 on, or a tablet wrote that on its
/// first launch. `false` and null are the first phone-sized screen, which
/// includes the Duo cover, and must not wipe a later choice or pin the
/// inner display.
bool legacyHorizontalScreenCountsAsUserSet(bool? stored) => stored == true;

/// Whether the wide layout and free rotation should follow this window.
///
/// A tablet-sized window always uses it, so unfolding iPhone Duo is not stuck
/// on a bool captured from the cover display. On a phone-sized window the
///「横屏适配」switch forces it on; until the user toggles that switch, a stored
/// bool is ignored.
bool useHorizontalLayout({
  required bool userSet,
  required bool storedHorizontalScreen,
  required double shortestSide,
  double? width,
  double? height,
}) {
  final duoInner =
      width != null &&
      height != null &&
      shortestSide >= kTabletShortestSide &&
      duoDisplay(width: width, height: height) == DuoDisplay.inner;
  // The inner display follows the live window. An iPad or another tablet
  // keeps the saved switch, which is what main did after the first launch.
  if (duoInner) return true;
  if (userSet) return storedHorizontalScreen;
  return false;
}

/// Which Duo display this window is, if it matches one.
enum DuoDisplay { outer, inner }

bool _near(double value, double target, double slack) =>
    (value - target).abs() <= slack;

/// Cover is about 466×678. Inner is about 669×951. Either edge may be width.
DuoDisplay? duoDisplay({required double width, required double height}) {
  final short = width < height ? width : height;
  final long = width < height ? height : width;
  if (_near(short, kIphoneDuoOuterShortestSide, 36) &&
      _near(long, kIphoneDuoOuterLongestSide, 48)) {
    return DuoDisplay.outer;
  }
  if (_near(short, kIphoneDuoInnerShortestSide, 36) &&
      _near(long, kIphoneDuoInnerLongestSide, 48)) {
    return DuoDisplay.inner;
  }
  return null;
}

/// Columns for a Duo window. Null for phones and iPads outside those sizes.
///
/// Portrait is the taller orientation. Unfolding the cover widens it, so the
/// inner display is landscape while the phone is still held upright.
int? duoGridColumns({required double width, required double height}) {
  final portrait = height >= width;
  return switch (duoDisplay(width: width, height: height)) {
    DuoDisplay.outer => portrait ? 2 : 3,
    DuoDisplay.inner => portrait ? 3 : 4,
    null => null,
  };
}

/// Widest the landscape video page lets the related-video column grow.
///
/// The tab row is laid out for at most this: three 96pt tabs plus the
/// danmaku button and icon. Wider than this, the player should keep the rest.
const double kLandscapeRelatedColumnMax = 425;

/// Narrowest that column may be once the window is wide enough for the band.
/// The old split stopped here, which is what left Duo inner landscape at
/// about 285pt.
const double kLandscapeRelatedColumnMin = 280;

/// Share of a Duo inner-landscape window for that column. 0.42 of ~951pt
/// is about 400pt, which fits the tab row. Other windows keep the old
/// 280–425pt clamp and do not use this share.
const double kLandscapeRelatedColumnShare = 0.42;

/// Width of the player column in the landscape video split.
///
/// The related-video column is the remainder. It used to be whatever was
/// left after a 50–70% player, then clamped to 280–425pt. Inner landscape
/// (~951×669) hits the 70% player cap, so the remainder sits on that 280pt
/// floor and the tabs, titles, and trailing controls are squeezed together.
/// There is no extra trailing gutter: player width plus this column is the
/// window width.
double landscapeVideoPlayerWidth({
  required double maxWidth,
  required double maxHeight,
}) {
  if (maxWidth <= 0) return 0;
  final ratio = maxHeight <= 0 ? 0.6 : maxHeight / maxWidth * 1.08;
  final clampedRatio = ratio < 0.5 ? 0.5 : (ratio > 0.7 ? 0.7 : ratio);
  final player = clampedRatio * maxWidth;
  if (maxWidth < 560) return player;
  final fromRatio = maxWidth - player;
  final innerLandscape =
      maxWidth >= maxHeight &&
      duoDisplay(width: maxWidth, height: maxHeight) == DuoDisplay.inner;
  // Only the Duo inner landscape was sitting on the 280pt floor. iPad and
  // other large windows keep the remainder clamped to 280–425pt.
  final preferred = innerLandscape
      ? max(fromRatio, maxWidth * kLandscapeRelatedColumnShare)
      : fromRatio;
  final cap = min(kLandscapeRelatedColumnMax, maxWidth / 2);
  final sidebar = preferred < kLandscapeRelatedColumnMin
      ? min(kLandscapeRelatedColumnMin, cap)
      : min(preferred, cap);
  return maxWidth - sidebar;
}

/// Column count for a max-extent grid.
///
/// iPhone Duo uses the display and its orientation. A wider tablet keeps the
/// generic count. Grids sized for two phone cards (max extent ≥ 400) also
/// keep the generic count, so a horizontal card row is not split into the
/// video-card column count.
int gridColumnCount({
  required double crossAxisExtent,
  required double maxCrossAxisExtent,
  double crossAxisSpacing = 0,
  double? windowWidth,
  double? windowHeight,
}) {
  final denominator = maxCrossAxisExtent + crossAxisSpacing;
  var count = denominator <= 0 ? 1 : (crossAxisExtent / denominator).ceil();
  if (count < 1) count = 1;
  if (windowWidth == null ||
      windowHeight == null ||
      maxCrossAxisExtent >= 400) {
    return count;
  }
  return duoGridColumns(width: windowWidth, height: windowHeight) ?? count;
}
