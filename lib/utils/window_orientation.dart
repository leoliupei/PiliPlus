import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/window_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:native_device_orientation/native_device_orientation.dart';

/// Whether [window] is the full display, so a later size jump can be a new
/// screen rather than a Split View pane.
bool windowFillsItsDisplay(Size window) {
  final views = WidgetsBinding.instance.platformDispatcher.views;
  if (views.isEmpty) return false;
  final view = views.first;
  final ratio = view.devicePixelRatio;
  if (ratio <= 0) return false;
  final display = view.display.size / ratio;
  return windowFillsDisplay(
    windowWidth: window.width,
    windowHeight: window.height,
    displayWidth: display.width,
    displayHeight: display.height,
  );
}

/// Reads a fully open hinge before the first orientation pass.
///
/// The interaction may not have fired yet. [WindowOrientationObserver] asks
/// again and listens for later changes. Android has no hinge here and stays
/// on the window-geometry latch.
Future<void> primeBookFold() async {
  final open = await DuoGeometry.hingeFullyOpen();
  _applyHinge(open);
  final size = DeviceUtils.size;
  if (size.shortestSide < kTabletShortestSide) {
    bookFoldSession.noteCover(size, fillsDisplay: windowFillsItsDisplay(size));
  }
}

void _applyHinge(bool open) {
  bookFoldSession.hingeFullyOpen = open;
  final size = DeviceUtils.size;
  if (open && size.shortestSide >= kTabletShortestSide) {
    bookFoldSession.latched = true;
  } else if (!open && size.shortestSide < kTabletShortestSide) {
    bookFoldSession.latched = false;
  }
}

/// Recomputes the orientation lock when the window crosses the pad breakpoint.
///
/// Rotation on a phone does not change the shortest side, so this does not
/// fight the player rotating into fullscreen. A book fold does: the cover is
/// phone-sized and the open display is tablet-sized.
///
/// A fold during fullscreen or its transition is remembered by
/// [PlPlayerController.syncWindowOrientations] and applied once the player
/// is back on the current window. [_tablet] still updates, because the
/// framework will not deliver this size change again.
class WindowOrientationObserver with WidgetsBindingObserver {
  WindowOrientationObserver() : _tablet = DeviceUtils.isTablet {
    final size = DeviceUtils.size;
    if (!_tablet) {
      bookFoldSession.noteCover(
        size,
        fillsDisplay: windowFillsItsDisplay(size),
      );
    }
    // Lives for the process. The stream retains the subscription.
    NativeDeviceOrientationPlatform.instance
        .onOrientationChanged(checkIsAutoRotate: false)
        .listen((params) {
          PlPlayerController.noteBookFoldGravity(params.orientation);
        });
    DuoGeometry.bindHinge((open) {
      _applyHinge(open);
      PlPlayerController.syncWindowOrientations();
      WidgetsBinding.instance.rootElement?.markNeedsBuild();
    });
  }

  bool _tablet;

  @override
  void didChangeMetrics() {
    final size = DeviceUtils.size;
    final filled = windowFillsItsDisplay(size);
    final tablet = size.shortestSide >= kTabletShortestSide;
    if (!tablet) {
      bookFoldSession.noteCover(size, fillsDisplay: filled);
    }
    if (tablet == _tablet) return;
    final wasTablet = _tablet;
    _tablet = tablet;
    if (!wasTablet && tablet) {
      bookFoldSession.considerUnfold(size, fillsDisplay: filled);
    }
    PlPlayerController.syncWindowOrientations(wasTablet: wasTablet);
  }
}
