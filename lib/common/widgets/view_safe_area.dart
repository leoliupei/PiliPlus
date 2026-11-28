import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

class ViewSafeArea extends StatelessWidget {
  const ViewSafeArea({
    super.key,
    this.top = false,
    this.left = true,
    this.right = true,
    this.extra = EdgeInsets.zero,
    required this.child,
  });

  final bool top;
  final bool left;
  final bool right;

  /// Occlusion the window safe area does not already include.
  ///
  /// Applied only on the edges this widget pads, and only as the larger of
  /// the two insets, so a fullscreen player is not padded twice.
  final EdgeInsets extra;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: .only(
        top: top ? max(padding.top, extra.top) : 0.0,
        left: left ? max(padding.left, extra.left) : 0.0,
        right: right ? max(padding.right, extra.right) : 0.0,
      ),
      child: child,
    );
  }
}
