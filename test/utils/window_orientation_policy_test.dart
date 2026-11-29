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

  test('the first and second unfold from the portrait cover request landscape', () {
    for (var unfold = 1; unfold <= 2; unfold++) {
      expect(
        windowOrientationLock(
          horizontalScreen: true,
          isTablet: true,
          enteringTablet: true,
          width: 951,
          height: 669,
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
        width: 669,
        height: 951,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.landscape,
    );
  });

  test('an upright inner display stays landscape, including a portrait window', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        width: 669,
        height: 951,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.landscape,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        width: 951,
        height: 669,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.landscape,
    );
    expect(
      orientationAfterUnfoldSettles(
        width: 669,
        height: 951,
        gravity: DeviceGravity.upright,
      ),
      WindowOrientationLock.landscape,
    );
  });

  test('turning the open phone puts the inner display in portrait', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: false,
        width: 951,
        height: 669,
        gravity: DeviceGravity.turned,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      orientationAfterUnfoldSettles(
        width: 951,
        height: 669,
        gravity: DeviceGravity.turned,
      ),
      WindowOrientationLock.portrait,
    );
  });

  test('crossing 600pt on an iPad does not lock landscape', () {
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: true,
        width: 1024,
        height: 768,
      ),
      WindowOrientationLock.free,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: true,
        enteringTablet: true,
        width: 800,
        height: 1280,
      ),
      WindowOrientationLock.free,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: false,
        isTablet: true,
        enteringTablet: true,
        width: 800,
        height: 1280,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      orientationAfterUnfoldSettles(
        width: 1024,
        height: 768,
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
        width: 402,
        height: 874,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: false,
        isTablet: false,
        enteringTablet: false,
        width: 874,
        height: 402,
      ),
      WindowOrientationLock.portrait,
    );
    expect(
      windowOrientationLock(
        horizontalScreen: true,
        isTablet: false,
        enteringTablet: false,
        width: 412,
        height: 915,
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
        width: 1024,
        height: 768,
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
        width: 466,
        height: 678,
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
        width: 466,
        height: 678,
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
