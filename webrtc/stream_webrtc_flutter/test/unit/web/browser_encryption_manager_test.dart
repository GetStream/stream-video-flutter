@TestOn('browser')
library;

// ignore_for_file: invalid_use_of_internal_member, implementation_imports, invalid_use_of_visible_for_testing_member

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_dart_webrtc/src/e2ee/browser_encryption_manager.dart';
import 'package:stream_dart_webrtc/src/third_party/dart_webrtc/rtc_rtp_receiver_impl.dart';
import 'package:stream_dart_webrtc/src/third_party/dart_webrtc/rtc_rtp_sender_impl.dart';
import 'package:stream_webrtc_interface/stream_webrtc_interface.dart';
import 'package:web/web.dart' as web;

/// Stands in for the E2EE worker and records what is posted to it.
class _FakeWorker {
  _FakeWorker() {
    object
      ..setProperty(
        'postMessage'.toJS,
        ((JSAny? message, [JSAny? transfer]) {
          if (failPosts) throw StateError('postMessage failed');
          posted.add(message.dartify()! as Map<Object?, Object?>);
        }).toJS,
      )
      ..setProperty('terminate'.toJS, (() => terminated = true).toJS);
  }

  final object = JSObject();
  final posted = <Map<Object?, Object?>>[];
  bool terminated = false;

  /// Whether `postMessage` throws.
  bool failPosts = false;

  web.Worker get worker => object as web.Worker;

  void send(Map<String, Object?> data) {
    object
        .getProperty<JSFunction>('onmessage'.toJS)
        .callAsFunction(
          null,
          web.MessageEvent('message', web.MessageEventInit(data: data.jsify())),
        );
  }

  void fail(String message) {
    object
        .getProperty<JSFunction>('onerror'.toJS)
        .callAsFunction(
          null,
          web.ErrorEvent('error', web.ErrorEventInit(message: message)),
        );
  }
}

/// A sender or receiver whose insertable streams can be taken once.
JSObject _endpoint(String kind) {
  final endpoint = JSObject()
    ..setProperty('track'.toJS, {'kind': kind}.jsify());
  var taken = false;
  endpoint.setProperty(
    'createEncodedStreams'.toJS,
    (() {
      if (taken) throw StateError('Streams already taken');
      taken = true;
      return JSObject()
        ..setProperty('readable'.toJS, JSObject())
        ..setProperty('writable'.toJS, JSObject());
    }).toJS,
  );
  return endpoint;
}

RTCRtpSenderWeb _sender(JSObject endpoint) =>
    RTCRtpSenderWeb(endpoint as web.RTCRtpSender, false);

RTCRtpReceiverWeb _receiver(JSObject endpoint) =>
    RTCRtpReceiverWeb(endpoint as web.RTCRtpReceiver);

void main() {
  late _FakeWorker fake;
  late BrowserEncryptionManager manager;
  final logs = <String>[];

  setUp(() {
    logs.clear();
    webRtcLogHandler = (level, tag, message) => logs.add('$level $message');
    fake = _FakeWorker();
    manager = BrowserEncryptionManager.withWorker(
      userId: 'me',
      algorithm: EncryptionAlgorithm.aes128Gcm,
      transformApi: EncodedTransformApi.insertableStreams,
      worker: fake.worker,
    );
  });

  tearDown(() async {
    webRtcLogHandler = null;
    await manager.dispose();
  });

  group('keys', () {
    test('setKey posts the key with its user and index', () async {
      await manager.setKey('alice', 3, Uint8List(16));

      final message = fake.posted.single;
      expect(message['type'], 'cmd.set_key');
      expect(message['userId'], 'alice');
      expect(message['keyIndex'], 3);
      expect((message['rawKey']! as ByteBuffer).lengthInBytes, 16);
    });

    test('setSharedKey posts the key with its index', () async {
      await manager.setSharedKey(0, Uint8List(16));

      final message = fake.posted.single;
      expect(message['type'], 'cmd.set_shared_key');
      expect(message['keyIndex'], 0);
    });

    test('rejects a key of the wrong length for the algorithm', () {
      expect(
        () => manager.setKey('alice', 0, Uint8List(32)),
        throwsArgumentError,
      );
      expect(() => manager.setSharedKey(0, Uint8List(15)), throwsArgumentError);
      expect(fake.posted, isEmpty);
    });

    test('rejects a key index outside 0 to 255', () {
      expect(
        () => manager.setKey('alice', 256, Uint8List(16)),
        throwsArgumentError,
      );
      expect(() => manager.removeSharedKey(-1), throwsArgumentError);
      expect(fake.posted, isEmpty);
    });

    test('rejects an empty user', () {
      expect(() => manager.setKey('', 0, Uint8List(16)), throwsArgumentError);
    });

    test('remove commands name what they remove', () async {
      await manager.removeKey('alice', 2);
      await manager.removeAllKeys('bob');
      await manager.removeSharedKey(1);

      expect(fake.posted, [
        {'type': 'cmd.remove_key', 'userId': 'alice', 'keyIndex': 2},
        {'type': 'cmd.remove_all_keys', 'userId': 'bob'},
        {'type': 'cmd.remove_shared_key', 'keyIndex': 1},
      ]);
    });
  });

  group('insertable streams', () {
    test('encrypt pipes the sender for the local user', () async {
      await manager.encrypt(
        _sender(_endpoint('video')),
        codec: 'vp8',
        trackType: E2eeTrackType.screenShare,
      );

      final message = fake.posted.single;
      expect(message['type'], 'cmd.setup_transform');
      expect(message['operation'], 'encode');
      expect(message['userId'], 'me');
      expect(message['codec'], 'vp8');
      expect(message['trackType'], 'SCREEN_SHARE');
      expect(message.containsKey('readable'), isTrue);
      expect(message.containsKey('writable'), isTrue);
    });

    test('encrypt rejects a video sender without a codec', () async {
      await expectLater(
        manager.encrypt(_sender(_endpoint('video'))),
        throwsArgumentError,
      );
      await expectLater(
        manager.encrypt(
          _sender(_endpoint('video')),
          trackType: E2eeTrackType.screenShare,
        ),
        throwsArgumentError,
      );
      expect(fake.posted, isEmpty);
    });

    test('encrypt takes an audio sender without a codec', () async {
      await manager.encrypt(_sender(_endpoint('audio')));

      final message = fake.posted.single;
      expect(message['trackType'], 'AUDIO');
      expect(message.containsKey('codec'), isFalse);
    });

    test('decrypt pipes the receiver for its user, by track kind', () async {
      await manager.decrypt(_receiver(_endpoint('audio')), userId: 'alice');

      final message = fake.posted.single;
      expect(message['operation'], 'decode');
      expect(message['userId'], 'alice');
      expect(message['trackType'], 'AUDIO');
      expect(message.containsKey('codec'), isFalse);
    });

    test('pipes a receiver once', () async {
      final receiver = _receiver(_endpoint('video'));

      await manager.decrypt(receiver, userId: 'alice');
      await manager.decrypt(receiver, userId: 'alice');

      expect(fake.posted, hasLength(1));
      expect(logs, isEmpty);
    });

    test(
      'leaves a receiver unmarked when the worker does not take it',
      () async {
        final endpoint = _endpoint('video');
        fake.failPosts = true;

        await expectLater(
          manager.decrypt(_receiver(endpoint), userId: 'alice'),
          throwsA(anything),
        );

        expect(endpoint.has('__streamE2eePiped'), isFalse);
      },
    );

    test('warns when a piped receiver is named for another user', () async {
      final receiver = _receiver(_endpoint('video'));

      await manager.decrypt(receiver, userId: 'alice');
      await manager.decrypt(receiver, userId: 'bob');

      expect(fake.posted, hasLength(1));
      expect(logs.single, contains('still decrypted as alice, not bob'));
    });
  });

  group('script transform', () {
    test('sets a transform on the receiver every time', () async {
      final worker = web.Worker(
        web.URL.createObjectURL(web.Blob(<JSAny>[''.toJS].toJS)).toJS,
      );
      final scriptManager = BrowserEncryptionManager.withWorker(
        userId: 'me',
        algorithm: EncryptionAlgorithm.aes128Gcm,
        transformApi: EncodedTransformApi.script,
        worker: worker,
      );
      addTearDown(scriptManager.dispose);
      final endpoint = _endpoint('video');

      await scriptManager.decrypt(_receiver(endpoint), userId: 'alice');
      final first = endpoint.getProperty<JSObject?>('transform'.toJS);
      await scriptManager.decrypt(_receiver(endpoint), userId: 'bob');
      final second = endpoint.getProperty<JSObject?>('transform'.toJS);

      expect(first, isNotNull);
      expect(second, isNot(same(first)));
    }, skip: !web.window.hasProperty('RTCRtpScriptTransform'.toJS).toDart);
  });

  group('worker messages', () {
    test('passes events on', () async {
      final event = manager.events.first;

      fake.send({'type': 'e2ee.missing_key', 'userId': 'alice'});

      expect((await event).type, E2eeEventType.missingKey);
    });

    test('logs a worker error instead of passing it on', () async {
      final events = <E2eeEvent>[];
      final subscription = manager.events.listen(events.add);
      addTearDown(subscription.cancel);

      fake.send({'type': 'e2ee.error', 'message': 'Transform setup failed'});
      await pumpEventQueue();

      expect(events, isEmpty);
      expect(logs.single, contains('Transform setup failed'));
    });

    test('a crashed worker is an error on events', () async {
      final error = manager.events.first;

      fake.fail('boom');

      await expectLater(error, throwsA(isA<StateError>()));
    });
  });

  group('dispose', () {
    test('terminates the worker and rejects further use', () async {
      await manager.dispose();

      expect(fake.terminated, isTrue);
      expect(manager.isDisposed, isTrue);
      expect(() => manager.setSharedKey(0, Uint8List(16)), throwsStateError);
      expect(
        () => manager.decrypt(_receiver(_endpoint('video')), userId: 'alice'),
        throwsStateError,
      );
    });

    test('closes events', () async {
      final done = manager.events.toList();

      await manager.dispose();

      expect(await done, isEmpty);
    });
  });
}
