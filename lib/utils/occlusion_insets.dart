import 'dart:math' show max;

import 'package:flutter/widgets.dart';

/// How close a system rect has to be to a screen edge to count as that edge.
///
/// The Duo status island sits on the camera edge. A rect in the middle of the
/// window, such as the hinge, is not an edge inset.
const double kOcclusionEdgeSlop = 8;

enum _Side { left, top, right, bottom }

/// Turns occlusion rects into one inset per edge.
///
/// Each rect that touches an edge contributes only to that edge. When it
/// touches two edges, the thinner inset wins, so a tall island on the right
/// insets the right side and does not push the whole page down. A full-width
/// status bar stays a top or bottom inset. Rects are in the same logical
/// coordinates as [viewSize].
EdgeInsets occlusionEdgeInsets({
  required Size viewSize,
  required List<Rect> regions,
}) {
  if (viewSize.width <= 0 || viewSize.height <= 0) return EdgeInsets.zero;
  var left = 0.0;
  var top = 0.0;
  var right = 0.0;
  var bottom = 0.0;
  final bounds = Offset.zero & viewSize;
  for (final region in regions) {
    final rect = region.intersect(bounds);
    if (rect.isEmpty) continue;
    final options = <(double, _Side)>[];
    if (rect.left <= kOcclusionEdgeSlop) {
      options.add((rect.right, _Side.left));
    }
    if (viewSize.width - rect.right <= kOcclusionEdgeSlop) {
      options.add((viewSize.width - rect.left, _Side.right));
    }
    if (rect.top <= kOcclusionEdgeSlop) {
      options.add((rect.bottom, _Side.top));
    }
    if (viewSize.height - rect.bottom <= kOcclusionEdgeSlop) {
      options.add((viewSize.height - rect.top, _Side.bottom));
    }
    if (options.isEmpty) continue;
    options.sort((a, b) => a.$1.compareTo(b.$1));
    final chosen = options.first;
    // A hinge-sized rect can touch an edge and still ask for half the window.
    // That is not the status island.
    final limit = switch (chosen.$2) {
      _Side.left || _Side.right => viewSize.width / 2,
      _Side.top || _Side.bottom => viewSize.height / 2,
    };
    if (chosen.$1 > limit) continue;
    switch (chosen.$2) {
      case _Side.left:
        left = max(left, chosen.$1);
      case _Side.top:
        top = max(top, chosen.$1);
      case _Side.right:
        right = max(right, chosen.$1);
      case _Side.bottom:
        bottom = max(bottom, chosen.$1);
    }
  }
  return EdgeInsets.fromLTRB(left, top, right, bottom);
}

/// Live window padding, widened by any occlusion the safe area does not cover.
EdgeInsets mergeViewPadding(EdgeInsets viewPadding, EdgeInsets occlusion) {
  return EdgeInsets.fromLTRB(
    max(viewPadding.left, occlusion.left),
    max(viewPadding.top, occlusion.top),
    max(viewPadding.right, occlusion.right),
    max(viewPadding.bottom, occlusion.bottom),
  );
}
