import 'dart:io' show Platform;

import 'package:PiliPlus/utils/occlusion_insets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Occlusion rects for the current window, as edge insets.
///
/// iOS reports the safe area through [MediaQuery.viewPadding]. The Duo camera
/// and status island can still draw outside that inset. The engine asks UIKit
/// for the status-bar frame and active occlusion regions; [occlusionEdgeInsets]
/// turns those rects into the extra padding.
abstract final class DuoOcclusion {
  static const _channel = MethodChannel('com.example.piliplus/duo_orientation');

  static EdgeInsets current = EdgeInsets.zero;

  static Future<EdgeInsets> refresh(Size viewSize) async {
    if (!Platform.isIOS) {
      current = EdgeInsets.zero;
      return current;
    }
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('occlusionInsets');
      final rects = <Rect>[];
      if (raw != null) {
        for (final item in raw) {
          if (item is! List || item.length < 4) continue;
          rects.add(
            Rect.fromLTWH(
              (item[0] as num).toDouble(),
              (item[1] as num).toDouble(),
              (item[2] as num).toDouble(),
              (item[3] as num).toDouble(),
            ),
          );
        }
      }
      current = occlusionEdgeInsets(viewSize: viewSize, regions: rects);
    } catch (_) {}
    return current;
  }
}
