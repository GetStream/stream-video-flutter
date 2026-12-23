import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/models/coordinator_models.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_client_open_api.dart';
import 'package:stream_video/src/latency/latency_service.dart';
import 'package:stream_video/src/latency/latency_settings.dart';
import 'package:stream_video/src/location/location_service.dart';
import 'package:stream_video/src/token/token_manager.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';
import '../fixtures/coordinator_json.dart';
import '../logger/impl/test_logger.dart';

const _playlistUrl = 'https://hls.example.com/call/master.m3u8';

/// How `CoordinatorClientOpenApi.joinCall` sends the HLS capability and
/// reads the playback grant of its answer.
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
    // The test binding answers every request itself; these need real sockets.
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);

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

    final tokenManager = TokenManager();
    await tokenManager.setTokenProvider(
      'user-1',
      tokenProvider: TokenProvider.static(UserToken.anonymous()),
    );
    final networkMonitor = MockInternetConnection();
    when(
      () => networkMonitor.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());

    client = CoordinatorClientOpenApi(
      rpcUrl: 'http://${server.address.host}:${server.port}',
      wsUrl: 'ws://${server.address.host}:${server.port}',
      apiKey: 'api-key',
      tokenManager: tokenManager,
      latencyService: const LatencyService(settings: LatencySettings()),
      retryPolicy: const RetryPolicy(),
      networkMonitor: networkMonitor,
      isAnonymous: true,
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

    expect(requestBodies.single.containsKey('playback_capabilities'), isFalse);
  });

  test('reads a playback grant', () async {
    playback = {
      'type': 'hls',
      'playlist_url': _playlistUrl,
      'reason': 'percentage',
      'stats_token': 'stats-token',
    };

    final joined = await join(enableHlsPlayback: true);

    final grant = joined.playback!;
    expect(grant.type, PlaybackResponseTypeEnum.hls);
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

  test('reads a grant with a reason this SDK does not know', () async {
    playback = {
      'type': 'hls',
      'playlist_url': _playlistUrl,
      'reason': 'a-new-reason',
    };

    final joined = await join(enableHlsPlayback: true);

    expect(joined.playback?.playlistUrl, _playlistUrl);
    expect(joined.playback?.reason.value, 'a-new-reason');
  });

  test('reads a grant of an unknown type, for the join to refuse', () async {
    playback = {
      'type': 'dash',
      'playlist_url': _playlistUrl,
      'reason': 'percentage',
    };

    final joined = await join(enableHlsPlayback: true);

    expect(joined.playback?.type.value, 'dash');
  });

  test('reads an answer without a grant as an SFU join', () async {
    final joined = await join(enableHlsPlayback: true);

    expect(joined.playback, isNull);
    expect(joined.credentials.sfuToken, 'sfu-token');
    expect(joined.credentials.sfuServer.name, 'sfu-1');
  });
}
