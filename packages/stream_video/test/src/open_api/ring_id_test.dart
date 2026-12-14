import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/open_api/video/coordinator/api.dart';

import '../fixtures/coordinator_json.dart';

/// The ring id a call sends back on its accept, reject and join, and the one
/// the ring, get-or-create and join responses carry.
///
/// A request without a ring id leaves the key out rather than sending null,
/// so it is what it was before the field existed. A regenerated client has
/// to keep that.
void main() {
  Map<String, dynamic> encoded(Map<String, dynamic> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, dynamic>;

  group('requests', () {
    test('an accept without a ring id sends nothing', () {
      expect(encoded(const AcceptCallRequest().toJson()), isEmpty);
    });

    test('an accept sends its ring id', () {
      expect(
        encoded(const AcceptCallRequest(ringId: 'ring-1').toJson()),
        {'ring_id': 'ring-1'},
      );
    });

    test('a reject without a ring id sends only its reason', () {
      expect(
        encoded(const RejectCallRequest(reason: 'decline').toJson()),
        {'reason': 'decline'},
      );
    });

    test('a reject sends its ring id next to the reason', () {
      expect(
        encoded(
          const RejectCallRequest(reason: 'decline', ringId: 'ring-1').toJson(),
        ),
        {'reason': 'decline', 'ring_id': 'ring-1'},
      );
    });

    test('a join without a ring id has no ring_id key', () {
      final json = encoded(const JoinCallRequest(location: 'AMS').toJson());

      expect(json.containsKey('ring_id'), isFalse);
    });

    test('a join sends its ring id', () {
      final json = encoded(
        const JoinCallRequest(location: 'AMS', ringId: 'ring-1').toJson(),
      );

      expect(json['ring_id'], 'ring-1');
    });
  });

  group('responses', () {
    Map<String, dynamic> getOrCreateJson() => {
      'call': minimalCallResponseJson(),
      'created': true,
      'duration': '1ms',
      'members': <dynamic>[],
      'own_capabilities': <dynamic>[],
    };

    Map<String, dynamic> joinJson() => {
      'call': minimalCallResponseJson(),
      'created': false,
      'credentials': {
        'ice_servers': <dynamic>[],
        'server': {'edge_name': '', 'url': '', 'ws_endpoint': ''},
        'token': '',
      },
      'duration': '1ms',
      'members': <dynamic>[],
      'own_capabilities': <dynamic>[],
      'stats_options': {'enable_rtc_stats': true, 'reporting_interval_ms': 1},
    };

    test('a get-or-create that rang carries the ring id', () {
      final json = getOrCreateJson()..['ring_id'] = 'ring-1';

      expect(GetOrCreateCallResponse.fromJson(json).ringId, 'ring-1');
      expect(
        GetOrCreateCallResponse.fromJson(getOrCreateJson()).ringId,
        isNull,
      );
    });

    test('a join that rang carries the ring id', () {
      final json = joinJson()..['ring_id'] = 'ring-1';

      expect(JoinCallResponse.fromJson(json).ringId, 'ring-1');
      expect(JoinCallResponse.fromJson(joinJson()).ringId, isNull);
    });

    test('a ring carries the ring id', () {
      final response = RingCallResponse.fromJson({
        'duration': '1ms',
        'members_ids': ['ada'],
        'ring_id': 'ring-1',
      });

      expect(response.ringId, 'ring-1');
    });
  });
}
