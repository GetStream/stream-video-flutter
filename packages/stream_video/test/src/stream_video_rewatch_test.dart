import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/stream_video.dart';

import '../test_helpers.dart';
import 'call/fixtures/data.dart';
import 'fixtures/coordinator_json.dart';

/// What the client does with the watched calls once the coordinator socket
/// is back.
void main() {
  late HttpServer server;
  late List<Map<String, dynamic>> requestBodies;
  late List<Map<String, dynamic>> answeredCalls;
  late StreamVideo streamVideo;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(SampleCallData.defaultCallMetadata);
  });

  setUp(() async {
    // The test binding answers every request itself; these need real sockets.
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);

    requestBodies = [];
    answeredCalls = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requestBodies.add(jsonDecode(body) as Map<String, dynamic>);
      request.response
        ..statusCode = HttpStatus.created
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'calls': [
              for (final call in answeredCalls)
                {
                  'call': call,
                  'members': <dynamic>[],
                  'own_capabilities': <dynamic>[],
                },
            ],
            'duration': '1ms',
          }),
        );
      await request.response.close();
    });

    final networkMonitor = MockInternetConnection();
    when(
      () => networkMonitor.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());

    streamVideo = StreamVideo.create(
      'api-key',
      // An anonymous user queries without waiting for a socket.
      user: User.anonymous(),
      options: StreamVideoOptions(
        coordinatorRpcUrl: 'http://${server.address.host}:${server.port}',
        autoConnect: false,
        clientEventsReportingEnabled: false,
        networkMonitorSettings: NetworkMonitorSettings(
          internetConnectionInstance: networkMonitor,
        ),
      ),
    );
  });

  tearDown(() async {
    await streamVideo.dispose();
    await server.close(force: true);
  });

  MockCall watch(StreamCallCid cid) {
    final call = MockCall();
    when(() => call.callCid).thenReturn(cid);
    streamVideo.state.setWatchedCall(call);
    return call;
  }

  test('a reconnect hands each watched call its current state', () async {
    final json = minimalCallResponseJson();
    final cid = StreamCallCid(cid: json['cid'] as String);
    answeredCalls = [json];
    final returned = watch(cid);
    final missing = watch(StreamCallCid(cid: 'livestream:not-returned'));

    streamVideo.debugHandleCoordinatorEvent(
      const CoordinatorReconnectedEvent(),
    );
    await untilCalled(() => returned.onRewatched(any()));

    final body = requestBodies.single;
    expect(body['watch'], isTrue);
    expect(body['filter_conditions'], {
      'cid': {
        r'$in': [cid.value, 'livestream:not-returned'],
      },
    });
    final metadata =
        verify(() => returned.onRewatched(captureAny())).captured.single
            as CallMetadata;
    expect(metadata.cid, cid);
    verifyNever(() => missing.onRewatched(any()));
  });

  test('a reconnect hands the state to an active call that another '
      'instance is watched for', () async {
    final json = minimalCallResponseJson();
    final cid = StreamCallCid(cid: json['cid'] as String);
    answeredCalls = [json];
    final lobby = watch(cid);
    final player = MockCall();
    when(() => player.callCid).thenReturn(cid);
    await streamVideo.state.setActiveCall(player);

    streamVideo.debugHandleCoordinatorEvent(
      const CoordinatorReconnectedEvent(),
    );
    await untilCalled(() => lobby.onRewatched(any()));
    await pumpEventQueue();

    verify(() => lobby.onRewatched(any())).called(1);
    verify(() => player.onRewatched(any())).called(1);
  });

  test('a reconnect without watched calls queries nothing', () async {
    streamVideo.debugHandleCoordinatorEvent(
      const CoordinatorReconnectedEvent(),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(requestBodies, isEmpty);
  });
}
