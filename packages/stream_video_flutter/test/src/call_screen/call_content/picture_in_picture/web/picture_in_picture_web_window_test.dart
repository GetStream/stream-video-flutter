import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/picture_in_picture_web_window.dart';

void main() {
  group('pictureInPictureGrid', () {
    ({int columns, int rows}) grid(Size size, int count) =>
        pictureInPictureGrid(
          size: size,
          count: count,
          spacing: 8,
          minTileSize: const Size(120, 90),
          tileAspectRatio: 4 / 3,
        );

    test('has no cells for nobody', () {
      expect(grid(const Size(300, 450), 0), (columns: 0, rows: 0));
    });

    test('has no cells for a window with no room', () {
      expect(grid(Size.zero, 3), (columns: 0, rows: 0));
    });

    test('stacks a few participants in a tall window', () {
      // The default window, less its padding and buttons.
      expect(grid(const Size(284, 440), 2), (columns: 1, rows: 2));
      expect(grid(const Size(284, 440), 3), (columns: 1, rows: 3));
    });

    test('puts participants side by side in a wide window', () {
      expect(grid(const Size(640, 240), 2), (columns: 2, rows: 1));
    });

    test('uses two columns once one column would be too small', () {
      expect(grid(const Size(284, 440), 6), (columns: 2, rows: 3));
    });

    test('leaves out those who would make every tile too small', () {
      // 2 columns of 120 and 4 rows of 90 fit; 8 of the 12 are shown.
      final result = grid(const Size(260, 400), 12);
      expect(result, (columns: 2, rows: 4));
    });

    test('shows one tile even when the window is smaller than a tile', () {
      expect(grid(const Size(80, 60), 3), (columns: 1, rows: 1));
    });
  });
}
