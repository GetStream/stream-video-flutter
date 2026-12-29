import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stream_core/stream_core.dart' show TokenManager, TokenProvider;
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_client_open_api.dart';
import 'package:stream_video/src/latency/latency_service.dart';
import 'package:stream_video/src/location/location_service.dart';
import 'package:stream_video/src/models/call_joined_data.dart';
import 'package:stream_video/src/token/token_source.dart';
import 'package:stream_video/stream_video.dart';

import '../fixtures/coordinator_json.dart';
import '../logger/impl/test_logger.dart';

const _playlistUrl = 'https://hls.example.com/call/master.m3u8';

/// How `CoordinatorClientOpenApi.joinCall` sends the HLS capability and
/// reads the transport of its answer.
void main() {
  late HttpServer server;
  late List<Map<String, dynamic>> requestBodies;
  late Map<String, dynamic>? playback;
  late CoordinatorClientOpenApi client;

  Map<String, dynamic> joinResponseJson() => {
    'call': minimalCallResponseJson(),
    'created': false,
    'credentials': {
      'ice_servers': <dynamic>[],
      'server': {
        'edge_name': 'sfu-1',
        'url': 'https://sfu-1.example.com',
        'ws_endpoint': 'wss://sfu-1.example.com/ws',
      },
      'token': 'sfu-token',
    },
    'duration': '12.3ms',
    'members': <dynamic>[],
    'own_capabilities': <dynamic>[],
    'playback': ?playback,
    'stats_options': {'enable_rtc_stats': true, 'reporting_interval_ms': 10000},
  };

  setUp(() async {
    requestBodies = [];
    playback = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requestBodies.add(jsonDecode(body) as Map<String, dynamic>);
      request.response
        ..statusCode = HttpStatus.created
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(joinResponseJson()));
      await request.response.close();
    });

    client = CoordinatorClientOpenApi(
      rpcUrl: 'http://127.0.0.1:${server.port}',
      wsUrl: 'ws://127.0.0.1:${server.port}',
      apiKey: 'api-key',
      tokenSource: TokenSource(
        TokenManager(
          userId: 'user-1',
          tokenProvider: TokenProvider.static(
            UserToken(_unsignedJwt('user-1')),
          ),
        ),
      ),
      latencyService: const LatencyService(settings: LatencySettings()),
      retryPolicy: const RetryPolicy(config: RetryConfig(rpcMaxRetries: 1)),
      locationService: LocationService(
        client: MockClient(
          (_) async => http.Response('', 200, headers: {'x-amz-cf-pop': 'AMS'}),
        ),
      ),
    );
  });

  tearDown(() => server.close(force: true));

  Future<CoordinatorJoined> join({bool enableHlsPlayback = false}) async {
    final result = await client.joinCall(
      callCid: StreamCallCid(cid: 'livestream:x'),
      enableHlsPlayback: enableHlsPlayback,
      unifiedSessionId: 'unified-session',
    );
    return result.getDataOrNull()!;
  }

  test('declares the HLS capability with enableHlsPlayback', () async {
    await join(enableHlsPlayback: true);

    final body = requestBodies.single;
    expect(body['playback_capabilities'], ['hls']);
    expect(body['unified_session_id'], 'unified-session');
  });

  test('declares no capability without enableHlsPlayback', () async {
    await join();

    expect(requestBodies.single['playback_capabilities'], isNull);
  });

  test('reads a playback grant as the HLS transport', () async {
    playback = {
      'type': 'hls',
      'playlist_url': _playlistUrl,
      'reason': 'percentage',
      'stats_token': 'stats-token',
    };

    final joined = await join(enableHlsPlayback: true);

    final transport = joined.transport;
    expect(transport, isA<CallJoinTransportHls>());
    final grant = (transport as CallJoinTransportHls).playback;
    expect(grant.type, PlaybackResponseType.hls);
    expect(grant.playlistUrl, _playlistUrl);
  });

  test('keeps the tokens and the playlist URL out of the log', () async {
    playback = {
      'type': 'hls',
      'playlist_url': _playlistUrl,
      'reason': 'percentage',
      'stats_token': 'stats-token',
    };
    final logger = installRecordingLogger(priority: Priority.verbose);

    await join(enableHlsPlayback: true);

    final joinLogs = logger.messages.where((m) => m.contains('[joinCall]'));
    expect(joinLogs, contains(contains('completed')));
    for (final secret in [_playlistUrl, 'stats-token', 'sfu-token']) {
      expect(joinLogs, isNot(contains(contains(secret))));
    }
  });

  test('reads an answer without a grant as the SFU transport', () async {
    final joined = await join(enableHlsPlayback: true);

    final transport = joined.transport;
    expect(transport, isA<CallJoinTransportSfu>());
    final credentials = (transport as CallJoinTransportSfu).credentials;
    expect(credentials.sfuToken, 'sfu-token');
    expect(credentials.sfuServer.name, 'sfu-1');
  });
}

/// A token for [userId] that is only ever read, never verified.
String _unsignedJwt(String userId) {
  String encode(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

  final header = encode({'alg': 'HS256', 'typ': 'JWT'});
  final payload = encode({'user_id': userId});
  return '$header.$payload.c2lnbmF0dXJl';
}
