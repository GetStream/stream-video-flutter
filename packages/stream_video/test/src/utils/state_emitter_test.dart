// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/stream_video.dart';

void main() {
  test('valueStream emits the current value, then each change', () async {
    final emitter = MutableStateEmitter(1);
    addTearDown(emitter.close);

    final values = <int>[];
    final subscription = emitter.valueStream.listen(values.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    emitter.value = 2;
    await pumpEventQueue();

    expect(values, [1, 2]);
  });
}
