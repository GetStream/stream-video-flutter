import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `web_files` is built by `melos run update:web_hls`; the version it holds
/// has to be the one `tool/web_bundle` pins.
void main() {
  test('web_files holds the pinned hls.js version', () {
    final package =
        jsonDecode(File('tool/web_bundle/package.json').readAsStringSync())
            as Map<String, Object?>;
    final pinned = (package['dependencies']! as Map<String, Object?>)['hls.js'];

    expect(File('web_files/VERSION').readAsStringSync().trim(), pinned);
    expect(File('web_files/hls.min.js').existsSync(), isTrue);
    expect(File('web_files/hls.worker.js').existsSync(), isTrue);
    expect(File('web_files/LICENSE').existsSync(), isTrue);
  });
}
