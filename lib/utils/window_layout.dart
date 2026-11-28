/// Logical shortest side used by the existing pad layout.
///
/// Keep this aligned with [DeviceUtils.isTablet] and the `isTablet` getter
/// added in `lib/scripts/media_query.patch`.
const double kTabletShortestSide = 600;

/// iPhone Duo cover display is 1398×2034 px at 3x (466×678 pt, 5.4").
const double kIphoneDuoOuterShortestSide = 466;

/// iPhone Duo inner display is 2007×2853 px at 3x (669×951 pt, 7.6").
const double kIphoneDuoInnerShortestSide = 669;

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
