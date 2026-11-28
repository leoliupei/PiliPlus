/// Logical shortest side used by the existing pad layout.
///
/// Keep this aligned with [DeviceUtils.isTablet] and the `isTablet` getter
/// added in `lib/scripts/media_query.patch`.
const double kTabletShortestSide = 600;

/// iPhone Duo cover display is 1398×2034 px at 3x (466×678 pt, 5.4").
const double kIphoneDuoOuterShortestSide = 466;

/// iPhone Duo inner display is 2007×2853 px at 3x (669×951 pt, 7.6").
const double kIphoneDuoInnerShortestSide = 669;

/// Content width band of that inner display after page insets and safe area.
///
/// A phone-tuned max extent yields 3 columns here. The crease splits the
/// panel in half, so the grid uses 4 (two on each side). Wider than this is
/// an iPad, which keeps the generic count.
const double kDuoInnerGridMinExtent = 560;
const double kDuoInnerGridMaxExtent = 700;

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

/// Column count for a max-extent grid.
///
/// The generic rule is unchanged. The one exception is a 3-column result on
/// the iPhone Duo inner display, which becomes 4 so the columns sit evenly
/// on either side of the crease.
int gridColumnCount({
  required double crossAxisExtent,
  required double maxCrossAxisExtent,
  double crossAxisSpacing = 0,
}) {
  final denominator = maxCrossAxisExtent + crossAxisSpacing;
  var count = denominator <= 0 ? 1 : (crossAxisExtent / denominator).ceil();
  if (count < 1) count = 1;
  if (count == 3 &&
      crossAxisExtent >= kDuoInnerGridMinExtent &&
      crossAxisExtent <= kDuoInnerGridMaxExtent) {
    return 4;
  }
  return count;
}
