import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/open_api/coordinator_ws.dart';
import 'package:stream_video/src/coordinator/open_api/error/open_api_error_code.dart';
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

String _tokenErrorFrame(int code) => jsonEncode({
  'error': {
    'StatusCode': 401,
    'code': code,
    'details': <int>[],
    'duration': '0.00ms',
    'exception_fields': <String, String>{},
    'message': 'token error $code',
    'more_info': '',
  },
});

String _connectedFrame(int connection) {
  final now = DateTime.utc(2026).toIso8601String();
  return jsonEncode({
    'type': 'connection.ok',
    'connection_id': 'connection-$connection',
    'created_at': now,
    'me': {
      'id': _userId,
      'created_at': now,
      'updated_at': now,
      'custom': <String, Object>{},
      'devices': <Object>[],
      'language': 'en',
      'role': 'user',
      'teams': <String>[],
    },
  });
}

/// A fake coordinator that records every token it receives.
///
/// It refuses the first [tokensToRefuse] tokens (all when null): it answers
/// with a [refusalCode] token error and closes the socket. It accepts the
/// rest with a connected event, and then closes the connections listed in
/// [droppedConnections] without an error. Opening a connection listed in
/// [failingConnections] throws, as a network failure would. Connections in
/// [brokenConnections] report an error and then close once connected, as a
/// socket broken by the network does. Connections are numbered from 1.
class _FakeCoordinator {
  int connections = 0;
  final sentTokens = <String?>[];
  int? tokensToRefuse;
  int refusalCode = OpenApiErrorCode.tokenExpired;
  final droppedConnections = <int>{};
  final failingConnections = <int>{};
  final brokenConnections = <int>{};

  /// Opening a connection listed here waits until it is completed.
  final pendingConnections = <int, Completer<void>>{};

  /// The connections still open: neither closed by the socket nor dropped.
  final openConnections = <int>{};

  Future<WebSocketChannel> connect(
    Uri uri, {
    Iterable<String>? protocols,
  }) async {
    final number = ++connections;
    await pendingConnections[number]?.future;
    if (failingConnections.contains(number)) {
      throw const SocketException('network is down');
    }
    openConnections.add(number);
    final controller = StreamController<String>();
    final channel = MockWebSocketChannel();
    final sink = MockWebSocketSink();
    when(() => channel.stream).thenAnswer((_) => controller.stream);
    when(() => channel.sink).thenReturn(sink);
    when(() => channel.closeCode).thenReturn(null);
    when(() => channel.closeReason).thenReturn(null);
    when(() => sink.close(any(), any())).thenAnswer((_) async {
      openConnections.remove(number);
      if (!controller.isClosed) await controller.close();
    });
    when(() => sink.add(any<dynamic>())).thenAnswer((invocation) {
      final message = jsonDecode(
        invocation.positionalArguments.first as String,
      );
      if (message is! Map || !message.containsKey('token')) return;
      sentTokens.add(message['token'] as String?);
      final limit = tokensToRefuse;
      final refuse = limit == null || sentTokens.length <= limit;
      scheduleMicrotask(() async {
        if (controller.isClosed) return;
        if (refuse) {
          controller.add(_tokenErrorFrame(refusalCode));
          openConnections.remove(number);
          await controller.close();
          return;
        }
        controller.add(_connectedFrame(number));
        if (brokenConnections.contains(number)) {
          // The server side is gone, but the client socket is not closed:
          // the SDK still has to close it.
          controller.addError(const SocketException('Connection reset'));
          await controller.close();
        } else if (droppedConnections.contains(number)) {
          openConnections.remove(number);
          await controller.close();
        }
      });
    });
    return channel;
  }
}

/// Lets the socket run every pending reconnect: the retry policy below
/// backs off by zero, so nothing waits on the clock.
Future<void> _settle() => pumpEventQueue();

void main() {
  late _FakeCoordinator server;
  late TokenManager tokenManager;
  late CoordinatorWebSocket ws;

  setUp(() {
    server = _FakeCoordinator();
    tokenManager = TokenManager();
  });

  Future<void> createSocket({Duration backoff = Duration.zero}) async {
    final networkMonitor = MockInternetConnection();
    when(
      () => networkMonitor.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());

    ws = CoordinatorWebSocket(
      'wss://coordinator.test/video/connect',
      apiKey: 'key',
      userInfo: const UserInfo(id: _userId),
      tokenManager: tokenManager,
      retryPolicy: RetryPolicy(backoff: (_, __) => backoff),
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

    test('an explicit connect that fails on the network is retried', () async {
      await ws.connect();
      await _settle();
      expect(ws.connectionState, ConnectionState.disconnected);

      server.failingConnections.add(2);
      await ws.connect();
      await _settle();

      // The failed second connection backs off and reconnects, and the
      // third is refused again.
      expect(server.connections, 3);
      expect(server.sentTokens, [_jwt(1), _jwt(1)]);
      expect(ws.connectionState, ConnectionState.disconnected);
    });

    test('a token issued ahead of the server clock is retried', () async {
      server
        ..refusalCode = OpenApiErrorCode.tokenDateIncorrect
        ..tokensToRefuse = 1;
      await ws.connect();
      await _settle();

      expect(server.connections, 2);
      expect(server.sentTokens, [_jwt(1), _jwt(1)]);
      expect(ws.connectionState, ConnectionState.connected);
    });
  });

  group('static token accepted by the server', () {
    setUp(() async {
      await tokenManager.setTokenProvider(
        _userId,
        tokenProvider: TokenProvider.static(UserToken.jwt(_jwt(1))),
      );
      await createSocket();
    });

    test('reconnects after the connection drops', () async {
      server
        ..tokensToRefuse = 0
        ..droppedConnections.add(1);
      await ws.connect();
      await _settle();

      expect(server.connections, 2);
      expect(server.sentTokens, [_jwt(1), _jwt(1)]);
      expect(ws.connectionState, ConnectionState.connected);
    });
  });

  group('socket broken by the network', () {
    setUp(() async {
      await tokenManager.setTokenProvider(
        _userId,
        tokenProvider: TokenProvider.static(UserToken.jwt(_jwt(1))),
      );
      server.tokensToRefuse = 0;
    });

    test('an error followed by a close reconnects once', () async {
      await createSocket();
      server.brokenConnections.add(1);
      await ws.connect();
      await _settle();

      expect(server.connections, 2);
      expect(server.openConnections, {2});
      expect(ws.connectionState, ConnectionState.connected);
    });

    test('disconnect cancels a scheduled reconnect', () async {
      await createSocket(backoff: const Duration(milliseconds: 100));
      server.brokenConnections.add(1);
      await ws.connect();
      await _settle();
      expect(server.connections, 1);

      await ws.disconnect();
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(server.connections, 1);
      expect(server.openConnections, isEmpty);
    });

    test('a stale pong timeout leaves the reconnect alone', () async {
      await createSocket();
      final opening = Completer<void>();
      server
        ..brokenConnections.add(1)
        ..pendingConnections[2] = opening;
      await ws.connect();
      await _settle();
      expect(server.connections, 2);

      // The pong timer of the broken socket fires while the reconnect is
      // still opening its socket.
      await ws.onPongTimeout(const Duration(seconds: 1));
      opening.complete();
      await _settle();

      expect(server.connections, 2);
      expect(server.openConnections, {2});
      expect(ws.connectionState, ConnectionState.connected);
    });

    test('a connect after disconnect reconnects after a drop', () async {
      await createSocket();
      await ws.connect();
      await _settle();
      await ws.disconnect();

      server.droppedConnections.add(2);
      await ws.connect();
      await _settle();

      expect(server.connections, 3);
      expect(server.openConnections, {3});
      expect(ws.connectionState, ConnectionState.connected);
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
