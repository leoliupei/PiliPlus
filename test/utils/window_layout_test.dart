import 'package:PiliPlus/utils/window_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('folded Duo outer display stays in the phone layout', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kIphoneDuoOuterShortestSide,
      ),
      isFalse,
    );
  });

  test('unfolded Duo inner display uses the pad layout', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kIphoneDuoInnerShortestSide,
        width: kIphoneDuoInnerLongestSide,
        height: kIphoneDuoInnerShortestSide,
      ),
      isTrue,
    );
    expect(
      kIphoneDuoInnerShortestSide,
      greaterThanOrEqualTo(kTabletShortestSide),
    );
    expect(kIphoneDuoOuterShortestSide, lessThan(kTabletShortestSide));
  });

  test('a first-launch snapshot of false does not stick after unfolding', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kIphoneDuoInnerShortestSide,
        width: kIphoneDuoInnerLongestSide,
        height: kIphoneDuoInnerShortestSide,
      ),
      isTrue,
    );
  });

  test('an explicit phone override still forces the wide layout', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: true,
        shortestSide: kIphoneDuoOuterShortestSide,
      ),
      isTrue,
    );
  });

  test(
    'turning the switch off does not pin the inner display to the phone layout',
    () {
      expect(
        useHorizontalLayout(
          userSet: true,
          storedHorizontalScreen: false,
          shortestSide: kIphoneDuoInnerShortestSide,
          width: kIphoneDuoInnerLongestSide,
          height: kIphoneDuoInnerShortestSide,
        ),
        isTrue,
      );
    },
  );

  test('an explicit off keeps a phone-sized window in portrait layout', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: false,
        shortestSide: kIphoneDuoOuterShortestSide,
      ),
      isFalse,
    );
  });

  test('inner landscape gives the related column a share of the live width', () {
    const width = kIphoneDuoInnerLongestSide;
    const height = kIphoneDuoInnerShortestSide;
    final player = landscapeVideoPlayerWidth(maxWidth: width, maxHeight: height);
    final side = width - player;
    // The old 50–70% player left this column on the 280pt floor (~285).
    expect(side, greaterThan(360));
    expect(side, closeTo(width * kLandscapeRelatedColumnShare, 0.01));
    expect(side, lessThanOrEqualTo(kLandscapeRelatedColumnMax));
    expect(player + side, width);
  });

  double legacySide(double width, double height) {
    var ratio = height / width * 1.08;
    if (ratio < 0.5) ratio = 0.5;
    if (ratio > 0.7) ratio = 0.7;
    final fromRatio = width - ratio * width;
    final side = fromRatio < 280
        ? 280.0
        : (fromRatio > 425 ? 425.0 : fromRatio);
    return side;
  }

  test('iPad landscape keeps the old related-column clamp', () {
    const sizes = <(double, double)>[
      (1366, 1024),
      (1194, 834),
      (1133, 744),
      (1024, 768),
    ];
    for (final (width, height) in sizes) {
      final player = landscapeVideoPlayerWidth(
        maxWidth: width,
        maxHeight: height,
      );
      expect(width - player, closeTo(legacySide(width, height), 0.01));
      expect(width - player, isNot(closeTo(width * 0.42, 1)));
    }
  });

  test('a short phone landscape does not shrink an already wide side column', () {
    const width = 844.0;
    const height = 390.0;
    final player = landscapeVideoPlayerWidth(maxWidth: width, maxHeight: height);
    final side = width - player;
    expect(side, closeTo(422, 0.5));
    expect(side, lessThanOrEqualTo(kLandscapeRelatedColumnMax));
  });

  test('a narrow window keeps the player ratio and adds no side gutter', () {
    const width = 500.0;
    const height = 300.0;
    final player = landscapeVideoPlayerWidth(maxWidth: width, maxHeight: height);
    expect(player, closeTo(width * (height / width * 1.08), 0.01));
    expect(player, lessThan(width));
  });

  test('phones and iPads keep the pre-Duo column count', () {
    int legacy(double extent, double maxExtent, [double spacing = 0]) {
      final count = (extent / (maxExtent + spacing)).ceil();
      return count < 1 ? 1 : count;
    }

    int columns(double width, double height, {double maxExtent = 240}) {
      return gridColumnCount(
        crossAxisExtent: width,
        maxCrossAxisExtent: maxExtent,
        windowWidth: width,
        windowHeight: height,
      );
    }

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
    ];
    for (final (width, height) in windows) {
      expect(columns(width, height), legacy(width, 240), reason: '$width×$height');
      expect(
        columns(width, height, maxExtent: 480),
        legacy(width, 480),
        reason: 'wide card $width×$height',
      );
    }
  });

  test('a saved 横屏适配 true is a user choice and a cover false is not', () {
    expect(legacyHorizontalScreenCountsAsUserSet(true), isTrue);
    expect(legacyHorizontalScreenCountsAsUserSet(false), isFalse);
    expect(legacyHorizontalScreenCountsAsUserSet(null), isFalse);
  });

  test('Duo columns follow the display and its orientation', () {
    const cardWidth = 240.0;
    const spacing = 8.0;
    int columns(double width, double height, {double? maxExtent}) {
      return gridColumnCount(
        crossAxisExtent: width,
        maxCrossAxisExtent: maxExtent ?? cardWidth,
        crossAxisSpacing: spacing,
        windowWidth: width,
        windowHeight: height,
      );
    }

    expect(columns(466, 678), 2);
    expect(columns(678, 466), 3);
    expect(columns(951, 669), 4);
    expect(columns(669, 951), 3);
    expect(
      duoDisplay(width: 466, height: 678),
      DuoDisplay.outer,
    );
    expect(
      duoDisplay(width: 951, height: 669),
      DuoDisplay.inner,
    );
    // A side rail can shrink the grid below the window. The inner landscape
    // window still uses four columns.
    expect(
      gridColumnCount(
        crossAxisExtent: 700,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
        windowWidth: 951,
        windowHeight: 669,
      ),
      4,
    );
    expect(columns(390, 844), 2);
    expect(columns(744, 1133), 3);
    expect(columns(1024, 768), 5);
    expect(columns(951, 669, maxExtent: cardWidth * 2), 2);
  });

  test('a non-Duo tablet keeps the saved 横屏适配 switch', () {
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: true,
        shortestSide: 820,
        width: 1180,
        height: 820,
      ),
      isTrue,
    );
    expect(
      useHorizontalLayout(
        userSet: true,
        storedHorizontalScreen: false,
        shortestSide: 820,
        width: 1180,
        height: 820,
      ),
      isFalse,
    );
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kTabletShortestSide,
        width: 800,
        height: 600,
      ),
      isFalse,
    );
  });
}
