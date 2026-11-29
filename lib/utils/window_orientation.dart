import 'dart:io' show Platform;

import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/window_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:native_device_orientation/native_device_orientation.dart';

/// Recomputes the orientation lock when the window crosses the pad breakpoint.
///
/// Rotation on a phone does not change [DeviceUtils.isTablet], so this does
/// not fight the player rotating into fullscreen. Folding and unfolding do.
///
/// A fold during fullscreen or its transition is remembered by
/// [PlPlayerController.syncWindowOrientations] and applied once the player
/// is back on the current window. [_tablet] still updates, because the
/// framework will not deliver this size change again.
class WindowOrientationObserver with WidgetsBindingObserver {
  WindowOrientationObserver() : _tablet = DeviceUtils.isTablet {
    if (!Platform.isIOS) return;
    // Lives for the process. The stream retains the subscription.
    NativeDeviceOrientationPlatform.instance
        .onOrientationChanged(checkIsAutoRotate: false)
        .listen((params) {
          PlPlayerController.noteDuoGravity(params.orientation);
        });
  }

  bool _tablet;
  Size? _phoneSize;

  @override
  void didChangeMetrics() {
    final size = DeviceUtils.size;
    final tablet = size.shortestSide >= kTabletShortestSide;
    if (!tablet) _phoneSize = size;
    if (tablet == _tablet) return;
    final wasTablet = _tablet;
    _tablet = tablet;
    final fromDuoCover =
        _phoneSize != null &&
        duoDisplay(width: _phoneSize!.width, height: _phoneSize!.height) ==
            DuoDisplay.outer;
    PlPlayerController.syncWindowOrientations(
      wasTablet: wasTablet,
      duoUnfold: !wasTablet && fromDuoCover,
    );
  }
}
