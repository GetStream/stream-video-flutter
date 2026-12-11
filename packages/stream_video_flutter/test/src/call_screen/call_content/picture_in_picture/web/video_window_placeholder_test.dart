import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video_flutter/src/call_screen/call_content/picture_in_picture/web/video_window_placeholder.dart';

void main() {
  VideoWindowPlaceholder placeholder(String name) => VideoWindowPlaceholder(
    name: name,
    background: const Color(0xFF000000),
    avatarBackground: const Color(0xFF111111),
    avatarForeground: const Color(0xFF222222),
    textColor: const Color(0xFFFFFFFF),
  );

  group('VideoWindowPlaceholder.initials', () {
    test('takes the first letter of the first two words', () {
      expect(placeholder('Rene Floor').initials, 'RF');
      expect(placeholder('rene van der floor').initials, 'RV');
    });

    test('takes one letter from one word', () {
      expect(placeholder('pipspike-a').initials, 'P');
    });

    test('ignores extra spaces', () {
      expect(placeholder('  Rene   Floor ').initials, 'RF');
    });

    test('keeps a character made of several code units whole', () {
      expect(placeholder('👩‍💻 Dev').initials, '👩‍💻D');
    });

    test('is empty for an empty name', () {
      expect(placeholder('').initials, '');
    });
  });

  test('placeholders with the same content are equal', () {
    expect(placeholder('Rene'), placeholder('Rene'));
    expect(placeholder('Rene'), isNot(placeholder('Floor')));
  });
}
