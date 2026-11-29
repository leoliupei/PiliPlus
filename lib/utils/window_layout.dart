import 'dart:math' show max, min;
import 'dart:ui' show Size;

/// Logical shortest side used by the existing pad layout.
///
/// Keep this aligned with [DeviceUtils.isTablet] and the `isTablet` getter
/// added in `lib/scripts/media_query.patch`.
const double kTabletShortestSide = 600;

/// Whether a value saved by the old horizontal-screen getter was a user choice.
///
/// `true` is kept: the user turned 横屏适配 on, or a tablet wrote that on its
/// first launch. `false` and null are the first phone-sized screen and must
/// not pin a later, larger window.
bool legacyHorizontalScreenCountsAsUserSet(bool? stored) => stored == true;

/// Whether the wide layout and free rotation should follow this window.
///
/// An explicit「横屏适配」choice is honored on a phone and on a tablet. A stored
/// false from the first phone-sized screen is not a choice, so an open book
/// fold still uses the wide layout. [bookFoldOpen] comes from the window
/// change, or from a fully open hinge, rather than from a device size.
bool useHorizontalLayout({
  required bool userSet,
  required bool storedHorizontalScreen,
  required double shortestSide,
  bool bookFoldOpen = false,
}) {
  if (bookFoldOpen && shortestSide >= kTabletShortestSide) return true;
  if (userSet) return storedHorizontalScreen;
  return false;
}

/// Widest the landscape video page lets the related-video column grow.
///
/// The tab row is laid out for at most this: three 96pt tabs plus the
/// danmaku button and icon. Wider than this, the player keeps the rest, so
/// a very wide tablet does not grow a column past the row it was built for.
const double kLandscapeRelatedColumnMax = 425;

/// Narrowest that column may be once the window is wide enough for the band.
const double kLandscapeRelatedColumnMin = 280;

/// Comfort share of the live window for that column.
///
/// A 50–70% player leaves about 30% on a 4:3 landscape, which is ~285pt on a
/// 951pt-wide window and squeezes the tab row. 0.42 of that width is ~399pt.
/// The share is capped at [kLandscapeRelatedColumnMax], so a wider tablet
/// keeps the extra width in the player. A phone landscape already leaves
/// about half the width, which is above this share, and stays on the cap.
const double kLandscapeRelatedColumnShare = 0.42;

/// Width of the player column in the landscape video split.
///
/// The related-video column is the remainder. There is no extra trailing
/// gutter: player width plus this column is the window width. Below 560pt
/// the window is only the player ratio.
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
  final preferred = max(fromRatio, maxWidth * kLandscapeRelatedColumnShare);
  final cap = min(kLandscapeRelatedColumnMax, maxWidth / 2);
  final sidebar = preferred < kLandscapeRelatedColumnMin
      ? min(kLandscapeRelatedColumnMin, cap)
      : min(preferred, cap);
  return maxWidth - sidebar;
}

/// Column count for a max-extent grid.
///
/// One width rule for every window: as many columns as fit the grid's own
/// cross-axis extent. A 240pt card with 8pt spacing yields 2, 3, 4, and 3
/// columns at 466, 678, 951, and 669pt, and the same count `ceil` produced
/// before any fold-specific override on a phone, an iPad, or an Android phone.
int gridColumnCount({
  required double crossAxisExtent,
  required double maxCrossAxisExtent,
  double crossAxisSpacing = 0,
}) {
  final denominator = maxCrossAxisExtent + crossAxisSpacing;
  final count = denominator <= 0 ? 1 : (crossAxisExtent / denominator).ceil();
  return count < 1 ? 1 : count;
}

/// An axis this close to its previous value is the same screen edge.
///
/// Split view keeps one edge while the other moves. A book fold replaces the
/// display, so both axes move. 4pt is above layout rounding and below the
/// ~9pt gap between a 678pt cover height and a 669pt open edge.
const double kBookFoldSameEdge = 4;

bool _sameEdge(double a, double b) => (a - b).abs() <= kBookFoldSameEdge;

/// Whether [width]×[height] is the opened display of a phone-sized cover.
///
/// The cover is portrait-or-landscape phone (shortest side under
/// [kTabletShortestSide]). The open window is tablet-sized. Its shorter edge
/// is about the cover's longer edge, and its longer edge is about twice the
/// cover's shorter edge, so the area roughly doubles and the open aspect is
/// the landscape book. A 466×678 cover opening to 951×669 (or the same
/// display reported as 669×951) matches. A window that keeps one axis, such
/// as an iPad Split View pane growing along the other axis, does not.
bool bookFoldGeometry({
  required double coverWidth,
  required double coverHeight,
  required double width,
  required double height,
}) {
  if (coverWidth <= 0 || coverHeight <= 0 || width <= 0 || height <= 0) {
    return false;
  }
  if (_sameEdge(coverWidth, width) || _sameEdge(coverHeight, height)) {
    return false;
  }
  final coverShort = min(coverWidth, coverHeight);
  final coverLong = max(coverWidth, coverHeight);
  final openShort = min(width, height);
  final openLong = max(width, height);
  if (coverShort >= kTabletShortestSide || openShort < kTabletShortestSide) {
    return false;
  }
  if ((openLong - coverLong).abs() / coverLong <= 0.12) return false;
  final shortSlack = max(48.0, coverLong * 0.12);
  final longSlack = max(80.0, coverShort * 2 * 0.15);
  if ((openShort - coverLong).abs() > shortSlack) return false;
  if ((openLong - coverShort * 2).abs() > longSlack) return false;
  final area = (openLong * openShort) / (coverLong * coverShort);
  return area >= 1.6 && area <= 2.5;
}

/// The Flutter view covers the display it is on.
///
/// Full-screen cover and full-screen open display both do. A Split View or
/// freeform pane is smaller than the display on at least one axis.
bool windowFillsDisplay({
  required double windowWidth,
  required double windowHeight,
  required double displayWidth,
  required double displayHeight,
}) {
  if (displayWidth <= 0 || displayHeight <= 0) return false;
  const slack = 8.0;
  final same =
      (windowWidth - displayWidth).abs() <= slack &&
      (windowHeight - displayHeight).abs() <= slack;
  final swapped =
      (windowWidth - displayHeight).abs() <= slack &&
      (windowHeight - displayWidth).abs() <= slack;
  return same || swapped;
}

/// Remembers the phone-sized window and whether the open window is a book fold.
///
/// The latch stays up while that tablet window is on screen, including after
/// it rotates, and drops when the window is phone-sized again. A fully open
/// hinge latches a cold start that never saw the cover.
final class BookFoldSession {
  Size? cover;
  bool coverFillsDisplay = false;
  bool hingeFullyOpen = false;
  bool latched = false;

  void noteCover(Size size, {required bool fillsDisplay}) {
    if (size.shortestSide <= 0 || size.shortestSide >= kTabletShortestSide) {
      return;
    }
    cover = size;
    coverFillsDisplay = fillsDisplay;
    latched = false;
  }

  bool matches(Size open, {required bool fillsDisplay}) {
    final cover = this.cover;
    if (cover == null || !coverFillsDisplay || !fillsDisplay) return false;
    return bookFoldGeometry(
      coverWidth: cover.width,
      coverHeight: cover.height,
      width: open.width,
      height: open.height,
    );
  }

  void considerUnfold(Size open, {required bool fillsDisplay}) {
    if (matches(open, fillsDisplay: fillsDisplay)) latched = true;
  }

  /// The wide layout and the landscape hold apply to this window.
  bool appliesTo({required double shortestSide}) {
    if (shortestSide < kTabletShortestSide) return false;
    return latched || hingeFullyOpen;
  }
}

final bookFoldSession = BookFoldSession();
