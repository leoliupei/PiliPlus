import 'package:PiliPlus/utils/duo_island.dart';
import 'package:flutter/animation.dart' show AnimationStatus;
import 'package:flutter/services.dart' show SystemUiOverlay;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the video page asks to collapse and other pages do not', () {
    expect(
      duoIslandRequest(videoPageVisible: true),
      DuoIslandRequest.collapsed,
    );
    expect(
      duoIslandRequest(videoPageVisible: false),
      DuoIslandRequest.automatic,
    );
  });

  test('a vertical bar collapses only when the system places one', () {
    expect(shouldCollapseVerticalBar(VerticalBarEdge.leading), isTrue);
    expect(shouldCollapseVerticalBar(VerticalBarEdge.trailing), isTrue);
    expect(shouldCollapseVerticalBar(VerticalBarEdge.unspecified), isFalse);
    expect(verticalBarEdgeFrom('leading'), VerticalBarEdge.leading);
    expect(verticalBarEdgeFrom('trailing'), VerticalBarEdge.trailing);
    expect(verticalBarEdgeFrom(null), VerticalBarEdge.unspecified);
    expect(verticalBarEdgeFrom('none'), VerticalBarEdge.unspecified);
    expect(
      videoPageTopInset(islandCollapsed: false, viewPaddingTop: 176),
      176,
    );
  });

  test('collapsed video chrome keeps the home indicator', () {
    expect(collapsedVideoOverlays, [SystemUiOverlay.bottom]);
  });

  test('collapsing the bar drops only the oversized top inset', () {
    expect(
      videoPageTopInset(islandCollapsed: true, viewPaddingTop: 82),
      0,
    );
    expect(
      videoPageTopInset(islandCollapsed: true, viewPaddingTop: 176),
      0,
    );
    expect(
      videoPageTopInset(islandCollapsed: true, viewPaddingTop: 59),
      59,
    );
    expect(
      videoPageTopInset(islandCollapsed: false, viewPaddingTop: 176),
      176,
    );
    expect(
      videoPageTopInset(islandCollapsed: false, viewPaddingTop: 47),
      47,
    );
  });

  test('the bar stays up until the video page covers the previous one', () {
    expect(
      duoIslandRouteSettled(
        entering: AnimationStatus.forward,
        coveredByNext: AnimationStatus.dismissed,
      ),
      isFalse,
    );
    expect(
      duoIslandRouteSettled(
        entering: AnimationStatus.completed,
        coveredByNext: AnimationStatus.dismissed,
      ),
      isTrue,
    );
    expect(
      duoIslandRouteSettled(
        entering: AnimationStatus.completed,
        coveredByNext: AnimationStatus.reverse,
      ),
      isFalse,
    );
    expect(
      duoIslandRouteSettled(
        entering: null,
        coveredByNext: null,
      ),
      isTrue,
    );
  });

  test('a video page pushed on another one keeps the bar collapsed', () {
    final depth = DuoIslandDepth()
      ..enter()
      ..enter();
    expect(depth.collapsed, isTrue);
    depth.leave();
    expect(depth.collapsed, isTrue);
    depth.leave();
    expect(depth.collapsed, isFalse);
    depth.leave();
    expect(depth.depth, 0);
  });
}
