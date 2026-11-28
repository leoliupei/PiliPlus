import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:flutter/widgets.dart';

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
  WindowOrientationObserver() : _tablet = DeviceUtils.isTablet;

  bool _tablet;

  @override
  void didChangeMetrics() {
    final tablet = DeviceUtils.isTablet;
    if (tablet == _tablet) return;
    final wasTablet = _tablet;
    _tablet = tablet;
    PlPlayerController.syncWindowOrientations(wasTablet: wasTablet);
  }
}
