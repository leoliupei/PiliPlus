import 'package:PiliPlus/plugin/pl_player/models/fullscreen_mode.dart';
import 'package:PiliPlus/utils/window_orientation_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exiting fullscreen restores orientation for every 全屏方向', () {
    for (final mode in FullScreenMode.values) {
      expect(
        shouldRestoreWindowOrientationOnFullscreenExit(
          mode: mode,
          explicitOrientation: false,
        ),
        isTrue,
        reason: mode.name,
      );
      expect(
        shouldRestoreWindowOrientationOnFullscreenExit(
          mode: mode,
          explicitOrientation: true,
        ),
        isTrue,
        reason: mode.name,
      );
    }
  });

  test('不改变当前方向 does not skip the restore on exit', () {
    expect(
      shouldRestoreWindowOrientationOnFullscreenExit(
        mode: FullScreenMode.none,
        explicitOrientation: false,
      ),
      isTrue,
    );
  });

  test('an idle window applies orientation immediately', () {
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: false,
        fullscreenTransition: false,
      ),
      isFalse,
    );
  });

  test('fullscreen defers a fold until exit restores the window', () {
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: true,
        fullscreenTransition: false,
      ),
      isTrue,
    );
  });

  test('a fold during the enter transition is deferred', () {
    // isFullScreen is set only after the transition, so this is the gap
    // where a fold used to call fullMode / portraitUpMode mid-transition.
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: false,
        fullscreenTransition: true,
      ),
      isTrue,
    );
  });

  test('a fold during the exit transition is deferred', () {
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: true,
        fullscreenTransition: true,
      ),
      isTrue,
    );
  });

  test('the first and second unfold of a book fold request landscape', () {
    for (var unfold = 1; unfold <= 2; unfold++) {
      expect(
        windowOrientationLock(
          horizontalScreen: true,
          isTablet: true,
          enteringTablet: true,
          bookFold: true,
        ),
        WindowOrientationLock.landscape,
        reason: 'unfold $unfold',
      );
    }
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: true,
        gravity: DeviceGravity.upright,
        bookFold: true,
      ),
      WindowOrientationLock.landscape,
    );
  });

  test('an upright book fold stays landscape', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        gravity: DeviceGravity.upright,
        bookFold: true,
      ),
      WindowOrientationLock.landscape,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        gravity: DeviceGravity.unknown,
        bookFold: true,
      ),
      WindowOrientationLock.landscape,
    );
    expect(
      orientationAfterUnfoldSettles(
        bookFold: true,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.landscape,
    );
  });

  test('turning the open book puts the window in portrait', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        gravity: DeviceGravity.turned,
        bookFold: true,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      orientationAfterUnfoldSettles(
        bookFold: true,
        gravity: DeviceGravity.turned,
      ),
      WindowOrientationLock.portrait,
    );
  });

  test(
    'the unfold itself stays landscape even if gravity is already turned',
    () {
      expect(
        windowOrientationLock(
          horizontalScreen: true,
          isTablet: true,
          enteringTablet: true,
          gravity: DeviceGravity.turned,
          bookFold: true,
        ),
        WindowOrientationLock.landscape,
      );
    },
  );

  test('crossing 600pt without a book fold does not lock landscape', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: true,
      ),
      WindowOrientationLock.free,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: false,
        isTablet: true,
        enteringTablet: true,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      orientationAfterUnfoldSettles(
        bookFold: false,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.free,
    );
  });

  test('a phone and a common Android phone stay on the old orientation', () {
    expect(
      windowOrientationLock(
        horizontalScreen: false,
        isTablet: false,
        enteringTablet: false,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: false,
        enteringTablet: false,
      ),
      WindowOrientationLock.free,
    );
  });

  test('an iPad keeps the free mask', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.free,
    );
  });

  test('folding back to the cover locks portrait', () {
    expect(
      windowOrientationLock(
        horizontalScreen: false,
        isTablet: false,
        enteringTablet: false,
      ),
      WindowOrientationLock.portrait,
    );
  });

  test('a phone with 横屏适配 still rotates freely', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: false,
        enteringTablet: false,
      ),
      WindowOrientationLock.free,
    );
  });

  test('the exit restore itself is not deferred', () {
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: true,
        fullscreenTransition: true,
        allowDuringFullScreen: true,
      ),
      isFalse,
    );
    expect(
      shouldDeferWindowOrientation(
        isFullScreen: false,
        fullscreenTransition: true,
        allowDuringFullScreen: true,
      ),
      isFalse,
    );
  });
}
