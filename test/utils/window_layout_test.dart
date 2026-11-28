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
