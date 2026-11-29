import 'package:PiliPlus/utils/duo_island.dart';
import 'package:flutter/services.dart' show SystemUiOverlay;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the video page collapses the Duo island and other pages do not', () {
    expect(
      duoIslandRequest(videoPageVisible: true),
      DuoIslandRequest.collapsed,
    );
    expect(
      duoIslandRequest(videoPageVisible: false),
      DuoIslandRequest.automatic,
    );
  });

  test('collapsed video chrome keeps the home indicator', () {
    expect(collapsedVideoOverlays, [SystemUiOverlay.bottom]);
  });

  test('a video page pushed on another one keeps the island collapsed', () {
    final depth = DuoIslandDepth();
    depth.enter();
    depth.enter();
    expect(depth.collapsed, isTrue);
    depth.leave();
    expect(depth.collapsed, isTrue);
    depth.leave();
    expect(depth.collapsed, isFalse);
    depth.leave();
    expect(depth.depth, 0);
  });
}
