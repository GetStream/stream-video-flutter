import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_ws.dart';
import 'package:stream_video/src/token/token_manager.dart';
import 'package:stream_video/src/ws/ws.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';

const _userId = 'test-user';

/// Builds an unsigned JWT for [_userId]; only its claims are read.
String _jwt(int n) {
  String encode(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final header = encode({'alg': 'HS256', 'typ': 'JWT'});
  final payload = encode({'user_id': _userId, 'n': n});
  return '$header.$payload.c2ln';
}

final _tokenExpiredFrame = jsonEncode({
  'error': {
    'StatusCode': 401,
    'code': 40,
    'details': <int>[],
    'duration': '0.00ms',
    'exception_fields': <String, String>{},
    'message': 'token is expired',
    'more_info': '',
  },
});

/// A fake coordinator that records every token it receives. It refuses the
/// first [tokensToRefuse] of them (all when null): it answers with a token
/// error and closes the socket.
class _FakeCoordinator {
  int connections = 0;
  final sentTokens = <String?>[];
  int? tokensToRefuse;

  Future<WebSocketChannel> connect(
    Uri uri, {
    Iterable<String>? protocols,
  }) async {
    connections++;
    final controller = StreamController<String>();
    final channel = MockWebSocketChannel();
    final sink = MockWebSocketSink();
    when(() => channel.stream).thenAnswer((_) => controller.stream);
    when(() => channel.sink).thenReturn(sink);
    when(() => channel.closeCode).thenReturn(null);
    when(() => channel.closeReason).thenReturn(null);
    when(() => sink.close(any(), any())).thenAnswer((_) async {
      if (!controller.isClosed) await controller.close();
    });
    when(() => sink.add(any<dynamic>())).thenAnswer((invocation) {
      final message = jsonDecode(
        invocation.positionalArguments.first as String,
      );
      if (message is! Map || !message.containsKey('token')) return;
      sentTokens.add(message['token'] as String?);
      final limit = tokensToRefuse;
      if (limit != null && sentTokens.length > limit) return;
      scheduleMicrotask(() async {
        if (controller.isClosed) return;
        controller.add(_tokenExpiredFrame);
        await controller.close();
      });
    });
    return channel;
  }
}

Future<void> _settle() => Future<void>.delayed(
  const Duration(milliseconds: 100),
);

void main() {
  late _FakeCoordinator server;
  late TokenManager tokenManager;
  late CoordinatorWebSocket ws;

  setUp(() {
    server = _FakeCoordinator();
    tokenManager = TokenManager();
  });

  Future<void> createSocket() async {
    final networkMonitor = MockInternetConnection();
    when(
      () => networkMonitor.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());

    ws = CoordinatorWebSocket(
      'wss://coordinator.test/video/connect',
      apiKey: 'key',
      userInfo: const UserInfo(id: _userId),
      tokenManager: tokenManager,
      retryPolicy: RetryPolicy(backoff: (_, __) => Duration.zero),
      networkMonitor: networkMonitor,
      webSocketChannelConnector: server.connect,
    );
  }

  tearDown(() async {
    await ws.disconnect();
  });

  group('static token refused by the server', () {
    setUp(() async {
      await tokenManager.setTokenProvider(
        _userId,
        tokenProvider: TokenProvider.static(UserToken.jwt(_jwt(1))),
      );
      await createSocket();
    });

    test('authenticates once and does not reconnect', () async {
      await ws.connect();
      await _settle();

      expect(server.sentTokens, [_jwt(1)]);
      expect(server.connections, 1);
      expect(ws.connectionState, ConnectionState.disconnected);

      // Nothing else happens later either.
      await _settle();
      expect(server.connections, 1);
      expect(server.sentTokens, hasLength(1));
    });

    test('an explicit connect gets one more attempt', () async {
      await ws.connect();
      await _settle();
      expect(server.sentTokens, hasLength(1));

      await ws.connect();
      await _settle();

      expect(server.sentTokens, [_jwt(1), _jwt(1)]);
      expect(server.connections, 2);
      expect(ws.connectionState, ConnectionState.disconnected);
    });
  });

  group('dynamic token refused by the server', () {
    var loads = 0;

    setUp(() async {
      loads = 0;
      await tokenManager.setTokenProvider(
        _userId,
        tokenProvider: TokenProvider.dynamic((_) async => _jwt(++loads)),
      );
      await createSocket();
    });

    test('refreshes the token once and reconnects', () async {
      server.tokensToRefuse = 1;
      await ws.connect();
      await _settle();

      expect(loads, 2);
      expect(server.connections, 2);
      expect(server.sentTokens, [_jwt(1), _jwt(2)]);
    });
  });
}
