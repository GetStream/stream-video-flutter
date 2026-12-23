import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/hls.dart';
import 'package:stream_video/src/state_emitter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart' hide Finder;
import 'package:stream_video_hls/src/method_channel_hls_player.dart';
import 'package:stream_video_hls/src/stream_hls_player.dart';
import 'package:stream_video_hls/stream_video_hls.dart';

const _url = 'https://example.com/playlist.m3u8';

void main() {
  late _FakeCall call;

  setUp(() => call = _FakeCall());

  Future<void> pumpRenderer(
    WidgetTester tester, {
    VideoFit videoFit = VideoFit.adaptive,
    Size size = const Size(400, 800),
    bool enablePictureInPicture = false,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox.fromSize(
            size: size,
            child: StreamHlsVideoRenderer(
              call: call,
              videoFit: videoFit,
              enablePictureInPicture: enablePictureInPicture,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('builder shows the renderer with the player properties', (
    tester,
  ) async {
    late Widget built;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          built = StreamHlsVideoRenderer.builder(
            context,
            LivestreamHlsVideoProperties(
              call: call,
              videoFit: VideoFit.cover,
              enablePictureInPicture: true,
            ),
          );
          return const SizedBox.shrink();
        },
      ),
    );

    expect(
      built,
      isA<StreamHlsVideoRenderer>()
          .having((r) => r.call, 'call', call)
          .having((r) => r.videoFit, 'videoFit', VideoFit.cover)
          .having(
            (r) => r.enablePictureInPicture,
            'enablePictureInPicture',
            isTrue,
          ),
    );
  });

  testWidgets('shows nothing while the call is not on HLS', (tester) async {
    call.player = _FakePlayer();
    call.playbackType = const PlaybackType.webRtc();
    await pumpRenderer(tester);

    expect(find.byKey(_FakePlayer.videoKey), findsNothing);
    expect((call.player! as _FakePlayer).starts, 0);
  });

  testWidgets('starts the player once and shows its video', (tester) async {
    final player = call.player = _FakePlayer();
    await pumpRenderer(tester);
    await pumpRenderer(tester);

    expect(find.byKey(_FakePlayer.videoKey), findsOneWidget);
    expect(player.starts, 1);
  });

  testWidgets('fits the video by orientation once its size is known', (
    tester,
  ) async {
    final player = call.player = _FakePlayer();
    await pumpRenderer(tester);
    expect(player.fits.last, BoxFit.contain);

    // Portrait video in a portrait renderer fills it.
    player.videoSize.value = const Size(720, 1280);
    await tester.pump();
    expect(player.fits.last, BoxFit.cover);

    // Landscape video in a portrait renderer is letterboxed.
    player.videoSize.value = const Size(1280, 720);
    await tester.pump();
    expect(player.fits.last, BoxFit.contain);
  });

  testWidgets('a set fit wins over the orientation', (tester) async {
    final player = call.player = _FakePlayer()
      ..videoSize.value = const Size(1280, 720);
    await pumpRenderer(tester, videoFit: VideoFit.cover);

    expect(player.fits.last, BoxFit.cover);
  });

  testWidgets('starts the new player after a broadcast restart', (
    tester,
  ) async {
    final first = call.player = _FakePlayer();
    await pumpRenderer(tester);

    final second = call.player = _FakePlayer();
    call.playbackType = const PlaybackType.hls(
      playlistUrl: '$_url?restart',
    );
    await tester.pump();

    expect(first.starts, 1);
    expect(second.starts, 1);
    expect(find.byKey(_FakePlayer.videoKey), findsOneWidget);
  });

  group('picture-in-picture requests', () {
    testWidgets('asks on mount and withdraws on dispose', (tester) async {
      final player = call.player = _FakePipPlayer();
      await pumpRenderer(tester, enablePictureInPicture: true);
      expect(player.requests, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(player.requests, 0);
      expect(player.log, ['add', 'remove']);
    });

    testWidgets('asks nothing without picture in picture', (tester) async {
      final player = call.player = _FakePipPlayer();
      await pumpRenderer(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(player.log, isEmpty);
    });

    testWidgets('follows the flag', (tester) async {
      final player = call.player = _FakePipPlayer();
      await pumpRenderer(tester, enablePictureInPicture: true);
      await pumpRenderer(tester, enablePictureInPicture: true);
      expect(player.requests, 1);

      await pumpRenderer(tester);
      await tester.pump();
      expect(player.requests, 0);

      await pumpRenderer(tester, enablePictureInPicture: true);
      expect(player.requests, 1);
      expect(player.log, ['add', 'remove', 'add']);
    });

    testWidgets('moves the request to the new player after a broadcast '
        'restart', (tester) async {
      final first = call.player = _FakePipPlayer();
      await pumpRenderer(tester, enablePictureInPicture: true);

      final second = call.player = _FakePipPlayer();
      call.playbackType = const PlaybackType.hls(
        playlistUrl: '$_url?restart',
      );
      await tester.pump();
      await tester.pump();

      expect(first.log, ['add', 'remove']);
      expect(second.log, ['add']);
    });

    testWidgets('withdraws nothing after a failed request', (tester) async {
      final player = call.player = _FakePipPlayer()..fail = true;
      await pumpRenderer(tester, enablePictureInPicture: true);
      await tester.pump();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(player.log, ['add']);
    });

    testWidgets('withdraws a request still in flight once it is counted', (
      tester,
    ) async {
      final player = call.player = _FakePipPlayer()
        ..pending = Completer<void>();
      await pumpRenderer(tester, enablePictureInPicture: true);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(player.log, ['add']);

      player.pending!.complete();
      await tester.pump();
      expect(player.log, ['add', 'remove']);
      expect(player.requests, 0);
    });
  });

  group('picture in picture on iOS', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel(hlsChannelName);
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      messenger.setMockMethodCallHandler(channel, (methodCall) async {
        calls.add(methodCall);
        if (methodCall.method == 'create') {
          return {'playerId': 7, 'textureId': 42};
        }
        return null;
      });
    });

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> goInactive(WidgetTester tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pump();
    }

    Iterable<Object?> sentFrames() => calls
        .where((c) => c.method == 'setPictureInPictureFrame')
        .map((c) => c.arguments);

    testWidgets(
      'reports where the video is when the app goes inactive',
      (
        tester,
      ) async {
        // Not disposed: closing its unheard events would never complete.
        final player = MethodChannelHlsPlayer(playlistUrl: _url);
        call.player = player;
        await pumpRenderer(
          tester,
          videoFit: VideoFit.cover,
          size: const Size(400, 300),
          enablePictureInPicture: true,
        );

        await goInactive(tester);

        // Centred in the 800x600 test view.
        expect(sentFrames(), [
          {
            'playerId': 7,
            'x': 200.0,
            'y': 150.0,
            'width': 400.0,
            'height': 300.0,
            'fill': true,
          },
        ]);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'reports nothing without picture in picture',
      (tester) async {
        // Not disposed: closing its unheard events would never complete.
        final player = MethodChannelHlsPlayer(playlistUrl: _url);
        call.player = player;
        await pumpRenderer(tester, size: const Size(400, 300));

        await goInactive(tester);

        expect(sentFrames(), isEmpty);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });

  testWidgets('shows nothing once playback failed', (tester) async {
    call.player = _FakePlayer();
    await pumpRenderer(tester);

    call
      ..player = null
      ..playbackType = const PlaybackType.hls(
        playlistUrl: _url,
        status: HlsPlaybackFailed(
          HlsPlaybackError(
            reason: HlsPlaybackErrorReason.network,
            code: 'load_timeout',
          ),
        ),
      );
    await tester.pump();

    expect(find.byKey(_FakePlayer.videoKey), findsNothing);
  });
}

class _FakeCall extends Fake implements Call {
  final _state = MutableStateEmitterImpl<CallState>(
    CallState(
      currentUserId: 'viewer',
      callCid: StreamCallCid(cid: 'livestream:test'),
      preferences: DefaultCallPreferences(),
    ).copyWith(playbackType: const PlaybackType.hls(playlistUrl: _url)),
    sync: true,
  );

  HlsPlayer? player;

  set playbackType(PlaybackType value) =>
      _state.value = _state.value.copyWith(playbackType: value);

  @override
  StateEmitter<CallState> get state => _state;

  @override
  Stream<T> partialState<T>(CallStateSelector<T> selector) =>
      _state.valueStream.map(selector).distinct();

  @override
  HlsPlayer? get hlsPlayer => player;

  @override
  StreamCallCid get callCid => _state.value.callCid;
}

// ignore: subtype_of_sealed_class
base class _FakePlayer extends StreamHlsPlayer {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');

  static const videoKey = ValueKey('hls-video');

  int starts = 0;
  final fits = <BoxFit>[];

  @override
  final ValueNotifier<Size?> videoSize = ValueNotifier(null);

  @override
  Future<void> start() async => starts++;

  @override
  Widget buildVideo(BoxFit fit) {
    fits.add(fit);
    return const SizedBox.expand(key: videoKey);
  }
}

// ignore: subtype_of_sealed_class
base class _FakePipPlayer extends _FakePlayer
    implements HlsPictureInPictureControl {
  final log = <String>[];
  int requests = 0;
  bool fail = false;
  Completer<void>? pending;

  @override
  Future<void> addPictureInPictureRequest() async {
    log.add('add');
    if (fail) throw StateError('no picture in picture');
    await pending?.future;
    requests++;
  }

  @override
  Future<void> removePictureInPictureRequest() async {
    log.add('remove');
    requests--;
  }

  @override
  Future<void> setPictureInPictureFrame(
    Rect frame, {
    required bool fill,
  }) async {}
}
