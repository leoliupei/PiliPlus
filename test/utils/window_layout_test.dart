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

  test('a wider tablet keeps the related column inside the existing cap', () {
    const width = 1366.0;
    const height = 1024.0;
    final player = landscapeVideoPlayerWidth(maxWidth: width, maxHeight: height);
    expect(width - player, kLandscapeRelatedColumnMax);
    expect(player, greaterThan(width / 2));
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

  test('the pad breakpoint is inclusive', () {
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kTabletShortestSide,
      ),
      isTrue,
    );
    expect(
      useHorizontalLayout(
        userSet: false,
        storedHorizontalScreen: false,
        shortestSide: kTabletShortestSide - 0.1,
      ),
      isFalse,
    );
  });
}
