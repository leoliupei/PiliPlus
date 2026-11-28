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
}) {
  if (shortestSide >= kTabletShortestSide) return true;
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
