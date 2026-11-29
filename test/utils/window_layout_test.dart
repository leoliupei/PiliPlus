import 'dart:ui' show Size;

import 'package:PiliPlus/utils/window_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a phone-sized window stays in the phone layout', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: 466,
      ),
      isFalse,
    );
  });

  test('an open book fold uses the wide layout', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: 669,
        bookFoldOpen: true,
      ),
      isTrue,
    );
    expect(669, greaterThanOrEqualTo(kTabletShortestSide));
    expect(466, lessThan(kTabletShortestSide));
  });

  test('a first-launch snapshot of false does not stick after unfolding', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: 669,
        bookFoldOpen: true,
      ),
      isTrue,
    );
  });

  test('an explicit phone override still forces the wide layout', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: true,
        shortestSide: 466,
      ),
      isTrue,
    );
  });

  test('turning the switch off does not pin an open book fold', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: false,
        shortestSide: 669,
        bookFoldOpen: true,
      ),
      isTrue,
    );
  });

  test('an explicit off keeps a phone-sized window in portrait layout', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: false,
        shortestSide: 466,
      ),
      isFalse,
    );
  });

  test('a 951pt landscape gives the related column 42% of the live width', () {
    const width = 951.0;
    const height = 669.0;
    final player = landscapeVideoPlayerWidth(
      maxWidth: width,
      maxHeight: height,
    );
    final side = width - player;
    // The 50–70% player leaves this column near 285pt. The comfort share
    // lifts it to 0.42 of the window.
    expect(side, closeTo(399.42, 0.01));
    expect(side, closeTo(width * kLandscapeRelatedColumnShare, 0.01));
    expect(side, lessThanOrEqualTo(kLandscapeRelatedColumnMax));
    expect(player + side, width);
  });

  test('wide landscapes use the same share, capped at 425pt', () {
    const sizes = <(double, double, double)>[
      // 10.9 / 11 / 12.9 / classic iPad landscape, and a 1280pt Android tablet.
      // The ratio remainder is 307–416pt; the cap holds the column at 425.
      (1180, 820, 425),
      (1194, 834, 425),
      (1366, 1024, 425),
      (1024, 768, 425),
      (1133, 744, 425),
      (1280, 800, 425),
    ];
    for (final (width, height, side) in sizes) {
      final player = landscapeVideoPlayerWidth(
        maxWidth: width,
        maxHeight: height,
      );
      expect(width - player, closeTo(side, 0.01), reason: '$width×$height');
      expect(player + (width - player), width);
      expect(player, greaterThan(width / 2));
    }
  });

  test('a mid-size tablet landscape eases the column below the 425pt cap', () {
    const width = 960.0;
    const height = 600.0;
    final player = landscapeVideoPlayerWidth(
      maxWidth: width,
      maxHeight: height,
    );
    expect(width - player, closeTo(403.2, 0.01));
    expect(player, closeTo(556.8, 0.01));
  });

  test('a phone landscape keeps the column on the existing cap', () {
    const samples = <(double, double, double)>[
      (852, 393, 425),
      (874, 402, 425),
      (956, 440, 425),
      (844, 390, 422),
      (915, 412, 425),
    ];
    for (final (width, height, side) in samples) {
      final player = landscapeVideoPlayerWidth(
        maxWidth: width,
        maxHeight: height,
      );
      expect(width - player, closeTo(side, 0.5), reason: '$width×$height');
      expect(width - player, lessThanOrEqualTo(kLandscapeRelatedColumnMax));
    }
  });

  test('a narrow window keeps the player ratio and adds no side gutter', () {
    const width = 500.0;
    const height = 300.0;
    final player = landscapeVideoPlayerWidth(
      maxWidth: width,
      maxHeight: height,
    );
    expect(player, closeTo(width * (height / width * 1.08), 0.01));
    expect(player, lessThan(width));
  });

  test('column count is the grid width divided by the card', () {
    int columns(double width, double height, {double maxExtent = 240}) {
      return gridColumnCount(
        crossAxisExtent: width,
        maxCrossAxisExtent: maxExtent,
        crossAxisSpacing: 8,
      );
    }

    int legacy(double extent, double maxExtent, [double spacing = 8]) {
      final count = (extent / (maxExtent + spacing)).ceil();
      return count < 1 ? 1 : count;
    }

    // Book-fold windows. 240pt card, 8pt spacing.
    expect(columns(466, 678), 2);
    expect(columns(678, 466), 3);
    expect(columns(951, 669), 4);
    expect(columns(669, 951), 3);

    const windows = <(double, double)>[
      (393, 852),
      (852, 393),
      (402, 874),
      (874, 402),
      (440, 956),
      (956, 440),
      (820, 1180),
      (1180, 820),
      (1024, 1366),
      (1366, 1024),
      (360, 800),
      (412, 915),
      (915, 412),
      (466, 678),
      (951, 669),
    ];
    for (final (width, height) in windows) {
      expect(
        columns(width, height),
        legacy(width, 240),
        reason: '$width×$height',
      );
      expect(
        columns(width, height, maxExtent: 480),
        legacy(width, 480),
        reason: 'wide card $width×$height',
      );
    }

    // A rail that narrows the grid uses that narrower width, on every device.
    expect(columns(700, 669), legacy(700, 240));
    expect(columns(951, 669, maxExtent: 480), 2);
  });

  test('a saved 横屏适配 true is a user choice and a cover false is not', () {
    expect(legacyHorizontalScreenCountsAsUserSet(true), isTrue);
    expect(legacyHorizontalScreenCountsAsUserSet(false), isFalse);
    expect(legacyHorizontalScreenCountsAsUserSet(null), isFalse);
  });

  test('a tablet that is not a book fold keeps the saved 横屏适配 switch', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: true,
        shortestSide: 820,
      ),
      isTrue,
    );
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: false,
        shortestSide: 820,
      ),
      isFalse,
    );
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kTabletShortestSide,
      ),
      isFalse,
    );
  });

  test('book-fold geometry is the doubled display, in either report', () {
    expect(
      bookFoldGeometry(
        coverWidth: 466,
        coverHeight: 678,
        width: 951,
        height: 669,
      ),
      isTrue,
    );
    expect(
      bookFoldGeometry(
        coverWidth: 466,
        coverHeight: 678,
        width: 669,
        height: 951,
      ),
      isTrue,
    );
    expect(
      bookFoldGeometry(
        coverWidth: 400,
        coverHeight: 700,
        width: 810,
        height: 690,
      ),
      isTrue,
    );
  });

  test('rotation and split view are not a book fold', () {
    expect(
      bookFoldGeometry(
        coverWidth: 402,
        coverHeight: 874,
        width: 874,
        height: 402,
      ),
      isFalse,
    );
    expect(
      bookFoldGeometry(
        coverWidth: 597,
        coverHeight: 834,
        width: 1194,
        height: 834,
      ),
      isFalse,
    );
    expect(
      bookFoldGeometry(
        coverWidth: 320,
        coverHeight: 1180,
        width: 820,
        height: 1180,
      ),
      isFalse,
    );
    expect(
      bookFoldGeometry(
        coverWidth: 820,
        coverHeight: 1180,
        width: 1180,
        height: 820,
      ),
      isFalse,
    );
  });

  test('a book fold latches only when both windows fill the display', () {
    final session = BookFoldSession()
      ..noteCover(const Size(466, 678), fillsDisplay: true)
      ..considerUnfold(const Size(951, 669), fillsDisplay: true);
    expect(session.latched, isTrue);
    expect(session.appliesTo(shortestSide: 669), isTrue);

    final split = BookFoldSession()
      ..noteCover(const Size(466, 678), fillsDisplay: false)
      ..considerUnfold(const Size(951, 669), fillsDisplay: true);
    expect(split.latched, isFalse);
    expect(split.appliesTo(shortestSide: 669), isFalse);

    final pane = BookFoldSession()
      ..noteCover(const Size(597, 834), fillsDisplay: true)
      ..considerUnfold(const Size(1194, 834), fillsDisplay: true);
    expect(pane.latched, isFalse);
  });

  test('folding back to a phone window drops the book-fold latch', () {
    final session = BookFoldSession()
      ..noteCover(const Size(466, 678), fillsDisplay: true)
      ..considerUnfold(const Size(951, 669), fillsDisplay: true)
      ..noteCover(const Size(466, 678), fillsDisplay: true);
    expect(session.latched, isFalse);
    expect(session.appliesTo(shortestSide: 466), isFalse);
  });

  test(
    'a fully open hinge applies on a tablet window without a cover sample',
    () {
      final session = BookFoldSession()..hingeFullyOpen = true;
      expect(session.appliesTo(shortestSide: 669), isTrue);
      expect(session.appliesTo(shortestSide: 466), isFalse);
      expect(session.appliesTo(shortestSide: 820), isTrue);
    },
  );

  test('the window fills its display only when the two sizes match', () {
    expect(
      windowFillsDisplay(
        windowWidth: 951,
        windowHeight: 669,
        displayWidth: 951,
        displayHeight: 669,
      ),
      isTrue,
    );
    expect(
      windowFillsDisplay(
        windowWidth: 597,
        windowHeight: 834,
        displayWidth: 1194,
        displayHeight: 834,
      ),
      isFalse,
    );
  });
}
