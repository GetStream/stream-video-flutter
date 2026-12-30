import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/open_api/video/coordinator/api.dart';

import '../fixtures/coordinator_json.dart';

/// The join payloads of an HLS playback grant, as the coordinator sends them.
void main() {
  group('JoinCallResponse – HLS playback grant', () {
    Map<String, dynamic> grantJson() => {
      'call': minimalCallResponseJson(),
      'created': false,
      // A grant carries no SFU: blank strings and no ICE servers.
      'credentials': {
        'ice_servers': <dynamic>[],
        'server': {'edge_name': '', 'url': '', 'ws_endpoint': ''},
        'token': '',
      },
      'duration': '12.3ms',
      'members': <dynamic>[],
      'own_capabilities': <dynamic>[],
      'playback': {
        'type': 'hls',
        'playlist_url': 'https://hls.example.com/call/master.m3u8',
        'reason': 'percentage',
        'stats_token': 'stats-token',
      },
      'stats_options': {
        'enable_rtc_stats': true,
        'reporting_interval_ms': 10000,
        'enable_hls_stats': true,
        'reporting_hls_interval_ms': 5000,
      },
    };

    test('decodes with blank credentials', () {
      final response = JoinCallResponse.fromJson(grantJson())!;

      expect(response.credentials.token, isEmpty);
      expect(response.credentials.iceServers, isEmpty);
      expect(response.credentials.server.url, isEmpty);
      expect(response.credentials.server.wsEndpoint, isEmpty);
    });

    test('carries the playback grant', () {
      final playback = JoinCallResponse.fromJson(grantJson())!.playback;

      expect(playback, isNotNull);
      expect(playback!.type, PlaybackResponseTypeEnum.hls);
      expect(playback.playlistUrl, 'https://hls.example.com/call/master.m3u8');
      expect(playback.reason, PlaybackResponseReasonEnum.percentage);
      expect(playback.statsToken, 'stats-token');
    });

    test('carries the HLS stats options', () {
      final statsOptions = JoinCallResponse.fromJson(grantJson())!.statsOptions;

      expect(statsOptions.enableHlsStats, isTrue);
      expect(statsOptions.reportingHlsIntervalMs, 5000);
    });

    test('has no playback on a WebRTC join', () {
      final json = grantJson()..remove('playback');

      expect(JoinCallResponse.fromJson(json)!.playback, isNull);
    });
  });

  group('JoinCallRequest – HLS capability', () {
    test('sends the capability and the unified session id', () {
      final request = JoinCallRequest(
        location: 'AMS',
        playbackCapabilities: [JoinCallRequestPlaybackCapabilitiesEnum.hls],
        unifiedSessionId: 'unified-session',
      );

      final json = jsonDecode(jsonEncode(request.toJson())) as Map;

      expect(json['playback_capabilities'], ['hls']);
      expect(json['unified_session_id'], 'unified-session');
    });

    test('leaves the capability out when the join cannot play HLS', () {
      final request = JoinCallRequest(location: 'AMS');

      final json = jsonDecode(jsonEncode(request.toJson())) as Map;

      expect(json.containsKey('playback_capabilities'), isFalse);
    });
  });
}
