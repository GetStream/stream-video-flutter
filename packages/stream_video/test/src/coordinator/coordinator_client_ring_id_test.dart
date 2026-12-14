import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_client_open_api.dart';
import 'package:stream_video/src/latency/latency_service.dart';
import 'package:stream_video/src/latency/latency_settings.dart';
import 'package:stream_video/src/token/token_manager.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';

/// A request the fake coordinator received.
typedef _Received = ({String body, String? contentType});

/// What the coordinator client puts on the wire for a call's ring id: the
/// `ring_id` of the accept and reject bodies, left out when the call knows of
/// no ring, so those requests are sent as before.
void main() {
  final cid = StreamCallCid(cid: 'default:test');

  late HttpServer server;
  late Map<String, _Received> received;
  late CoordinatorClientOpenApi client;

  setUp(() async {
    // The test binding answers every request itself; these need real sockets.
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);

    received = {};
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final path = request.uri.path;
      received[path.substring(path.lastIndexOf('/') + 1)] = (
        body: await utf8.decoder.bind(request).join(),
        contentType: request.headers.value(HttpHeaders.contentTypeHeader),
      );
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'duration': '1ms'}));
      await request.response.close();
    });

    final tokenManager = TokenManager();
    await tokenManager.setTokenProvider(
      'test-user',
      tokenProvider: TokenProvider.static(UserToken.anonymous()),
    );
    final networkMonitor = MockInternetConnection();
    when(
      () => networkMonitor.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());

    client = CoordinatorClientOpenApi(
      rpcUrl: 'http://${server.address.host}:${server.port}',
      wsUrl: 'ws://${server.address.host}:${server.port}',
      apiKey: 'test-key',
      tokenManager: tokenManager,
      latencyService: const LatencyService(settings: LatencySettings()),
      retryPolicy: const RetryPolicy(),
      networkMonitor: networkMonitor,
      isAnonymous: true,
    );
  });

  tearDown(() => server.close(force: true));

  test('an accept sends the ring id as JSON', () async {
    final result = await client.acceptCall(cid: cid, ringId: 'ring-1');

    expect(result.isSuccess, isTrue);
    expect(jsonDecode(received['accept']!.body), {'ring_id': 'ring-1'});
    expect(received['accept']!.contentType, startsWith('application/json'));
  });

  test('an accept without a ring id is sent as before', () async {
    await client.acceptCall(cid: cid);

    expect(received['accept']!.body, isEmpty);
    expect(received['accept']!.contentType, isNot(contains('json')));
  });

  test('a reject sends the ring id next to the reason', () async {
    final result = await client.rejectCall(
      cid: cid,
      reason: 'decline',
      ringId: 'ring-1',
    );

    expect(result.isSuccess, isTrue);
    expect(jsonDecode(received['reject']!.body), {
      'reason': 'decline',
      'ring_id': 'ring-1',
    });
  });

  test('a reject without a ring id sends what it sent before', () async {
    await client.rejectCall(cid: cid, reason: 'decline');

    expect(received['reject']!.body, '{"reason":"decline"}');
  });
}
