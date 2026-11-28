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
