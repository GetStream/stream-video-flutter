import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core/stream_core.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_client_open_api.dart';
import 'package:stream_video/src/latency/latency_service.dart';
import 'package:stream_video/src/latency/latency_settings.dart';
import 'package:stream_video/src/location/location_service.dart';
import 'package:stream_video/src/models/call_cid.dart';
import 'package:stream_video/src/retry/retry_policy.dart';
import 'package:stream_video/src/token/token_source.dart';

class _FixedLocationService extends LocationService {
  @override
  Future<String> getLocation({
    Duration timeout = const Duration(milliseconds: 2000),
    int maxAttempts = 3,
  }) async => 'AMS';
}

/// What the coordinator client puts on the wire for a call's ring id: the
/// `ring_id` of the accept, reject and join bodies, left out when the call
/// knows of no ring.
void main() {
  final cid = StreamCallCid(cid: 'default:test');

  late HttpServer server;
  late Map<String, String> bodies;
  late CoordinatorClientOpenApi client;

  setUp(() async {
    // The test binding answers every request itself; these need real sockets.
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);

    bodies = {};
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final path = request.uri.path;
      bodies[path.substring(path.lastIndexOf('/') + 1)] = await utf8.decoder
          .bind(request)
          .join();
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'duration': '1ms'}));
      await request.response.close();
    });

    client = CoordinatorClientOpenApi(
      rpcUrl: 'http://${server.address.host}:${server.port}',
      wsUrl: 'ws://${server.address.host}:${server.port}',
      apiKey: 'test-key',
      tokenSource: TokenSource(
        TokenManager(
          userId: User.anonymousUserId,
          tokenProvider: TokenProvider.static(UserToken.anonymous()),
        ),
      ),
      latencyService: const LatencyService(settings: LatencySettings()),
      retryPolicy: const RetryPolicy(),
      isAnonymous: true,
      locationService: _FixedLocationService(),
    );
  });

  tearDown(() => server.close(force: true));

  Map<String, dynamic> body(String endpoint) =>
      jsonDecode(bodies[endpoint]!) as Map<String, dynamic>;

  test('an accept sends the ring id', () async {
    final result = await client.acceptCall(cid: cid, ringId: 'ring-1');

    expect(result.isSuccess, isTrue);
    expect(body('accept'), {'ring_id': 'ring-1'});
  });

  test('an accept without a ring id sends an empty object', () async {
    await client.acceptCall(cid: cid);

    // The generated client sends an absent optional body as an empty object.
    expect(bodies['accept'], '{}');
  });

  test('a reject sends the ring id next to the reason', () async {
    await client.rejectCall(cid: cid, reason: 'decline', ringId: 'ring-1');

    expect(body('reject'), {'reason': 'decline', 'ring_id': 'ring-1'});
  });

  test('a reject without a ring id sends a null ring id', () async {
    await client.rejectCall(cid: cid, reason: 'decline');

    expect(body('reject'), {'reason': 'decline', 'ring_id': null});
  });

  test('a join sends the ring id', () async {
    await client.joinCall(callCid: cid, ringId: 'ring-1');

    expect(body('join')['ring_id'], 'ring-1');
  });

  test('a join without a ring id sends a null ring id', () async {
    await client.joinCall(callCid: cid);

    expect(body('join'), containsPair('ring_id', null));
  });
}
