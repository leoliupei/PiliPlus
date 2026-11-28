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

  test('outer Duo content stays two columns and inner content uses four', () {
    const cardWidth = 240.0;
    const spacing = 8.0;
    expect(
      gridColumnCount(
        crossAxisExtent: 442,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      2,
    );
    expect(
      gridColumnCount(
        crossAxisExtent: kIphoneDuoOuterShortestSide,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      2,
    );
    expect(
      gridColumnCount(
        crossAxisExtent: 645,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      4,
    );
    expect(
      gridColumnCount(
        crossAxisExtent: kIphoneDuoInnerShortestSide,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      4,
    );
    expect(
      gridColumnCount(
        crossAxisExtent: 390,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      2,
    );
    // iPad mini portrait is outside the inner-display band.
    expect(
      gridColumnCount(
        crossAxisExtent: 744,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      3,
    );
    expect(
      gridColumnCount(
        crossAxisExtent: 834,
        maxCrossAxisExtent: cardWidth,
        crossAxisSpacing: spacing,
      ),
      4,
    );
    // Wide cards that are already two columns on the inner display stay two.
    expect(
      gridColumnCount(
        crossAxisExtent: 645,
        maxCrossAxisExtent: cardWidth * 2,
        crossAxisSpacing: spacing,
      ),
      2,
    );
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
