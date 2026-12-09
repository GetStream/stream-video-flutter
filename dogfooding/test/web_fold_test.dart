import 'package:flutter/widgets.dart';
import 'package:flutter_dogfooding/widgets/web_fold/web_fold_features.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WebFold.fromSegments', () {
    test('reads two segments side by side as a fold across the width', () {
      final fold = WebFold.fromSegments(const [
        Rect.fromLTWH(0, 0, 476, 543),
        Rect.fromLTWH(476, 0, 476, 543),
      ], posture: 'folded');

      expect(
        fold,
        const WebFold(
          axis: Axis.horizontal,
          position: 476,
          extent: 0,
          halfOpened: true,
        ),
      );
    });

    test('reads two stacked segments as a fold across the height', () {
      final fold = WebFold.fromSegments(const [
        Rect.fromLTWH(0, 0, 669, 350),
        Rect.fromLTWH(0, 350, 669, 476),
      ], posture: 'folded');

      expect(
        fold,
        const WebFold(
          axis: Axis.vertical,
          position: 350,
          extent: 0,
          halfOpened: true,
        ),
      );
    });

    test('reads the gap between two screens as the fold width', () {
      final fold = WebFold.fromSegments(const [
        Rect.fromLTWH(0, 0, 400, 600),
        Rect.fromLTWH(420, 0, 400, 600),
      ], posture: 'folded');

      expect(fold?.position, 400);
      expect(fold?.extent, 20);
    });

    test('is flat in the continuous posture', () {
      final fold = WebFold.fromSegments(const [
        Rect.fromLTWH(0, 0, 476, 543),
        Rect.fromLTWH(476, 0, 476, 543),
      ], posture: 'continuous');

      expect(fold?.halfOpened, isFalse);
    });

    test('is half open when the browser reports no posture', () {
      final fold = WebFold.fromSegments(const [
        Rect.fromLTWH(0, 0, 476, 543),
        Rect.fromLTWH(476, 0, 476, 543),
      ]);

      expect(fold?.halfOpened, isTrue);
    });

    test('has no fold with a single segment', () {
      expect(
        WebFold.fromSegments(const [Rect.fromLTWH(0, 0, 951, 543)]),
        isNull,
      );
    });

    test('has no fold when the segments overlap', () {
      expect(
        WebFold.fromSegments(const [
          Rect.fromLTWH(0, 0, 500, 543),
          Rect.fromLTWH(450, 0, 500, 543),
        ]),
        isNull,
      );
    });
  });
}
