import 'package:PiliPlus/utils/occlusion_insets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a tall island on the inner landscape right edge insets only the right', () {
    final insets = occlusionEdgeInsets(
      viewSize: const Size(951, 669),
      regions: const [Rect.fromLTWH(879, 0, 72, 240)],
    );
    expect(insets.right, 72);
    expect(insets.left, 0);
    expect(insets.top, 0);
    expect(insets.bottom, 0);
  });

  test('outer portrait keeps the player title clear of a right-side island', () {
    final insets = occlusionEdgeInsets(
      viewSize: const Size(466, 678),
      regions: const [Rect.fromLTWH(396, 8, 70, 180)],
    );
    expect(insets.right, 70);
    expect(insets.top, 0);
    expect(insets.left, 0);
  });

  test('a full-width status bar stays a top inset', () {
    final insets = occlusionEdgeInsets(
      viewSize: const Size(466, 678),
      regions: const [Rect.fromLTWH(0, 0, 466, 54)],
    );
    expect(insets.top, 54);
    expect(insets.left, 0);
    expect(insets.right, 0);
  });

  test('a full-height rail on the right insets that edge', () {
    final insets = occlusionEdgeInsets(
      viewSize: const Size(951, 669),
      regions: const [Rect.fromLTWH(867, 0, 84, 669)],
    );
    expect(insets.right, 84);
    expect(insets.top, 0);
    expect(insets.bottom, 0);
  });

  test('a rect in the middle is not an edge inset', () {
    final insets = occlusionEdgeInsets(
      viewSize: const Size(951, 669),
      regions: const [
        Rect.fromLTWH(450, 280, 50, 80),
        Rect.fromLTWH(460, 0, 31, 669),
      ],
    );
    expect(insets, EdgeInsets.zero);
  });

  test('the safe area and the island combine per edge', () {
    final merged = mergeViewPadding(
      const EdgeInsets.only(top: 54, bottom: 21),
      const EdgeInsets.only(top: 20, right: 72),
    );
    expect(merged.top, 54);
    expect(merged.right, 72);
    expect(merged.bottom, 21);
    expect(merged.left, 0);
  });
}
