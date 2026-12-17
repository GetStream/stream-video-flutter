import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/ws/ws.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';

void main() {
  late WebSocketChannel webSocketChannel;
  late WebSocketSink webSocketSink;
  late StreamWebSocket webSocket;

  Future<WebSocketChannel> defaultChannelProvider(
    Uri uri, {
    Iterable<String>? protocols,
  }) async => webSocketChannel;

  setUp(() {
    webSocketChannel = MockWebSocketChannel();

    webSocketSink = MockWebSocketSink();
    when(() => webSocketChannel.sink).thenReturn(webSocketSink);

    var webSocketController = StreamController<String>.broadcast();
    when(() => webSocketChannel.stream).thenAnswer(
      (_) => webSocketController.stream,
    );
    when(() => webSocketSink.add(any<dynamic>())).thenAnswer((invocation) {
      webSocketController.add(invocation.positionalArguments.first);
    });
    when(() => webSocketSink.close(any(), any())).thenAnswer(
      (_) async {
        await webSocketController.close();
        // re-initializing for future events
        webSocketController = StreamController<String>.broadcast();
      },
    );
  });

  tearDown(() {
    webSocket.disconnect();
  });

  test('connect successfully', () async {
    webSocket = TestWebSocket(
      'ws://<local-ip>:8800',
      webSocketChannelConnector: defaultChannelProvider,
    );

    final result = await webSocket.connect();
    expect(result, isA<Success<None>>());
  });

  test('connect fails', () async {
    Future<WebSocketChannel> failingChannelProvider(
      Uri uri, {
      Iterable<String>? protocols,
    }) async => throw Exception('test');

    webSocket = TestWebSocket(
      'ws://<local-ip>:8800',
      webSocketChannelConnector: failingChannelProvider,
    );

    final result = await webSocket.connect();
    expect(result, isA<Failure>());
  });

  test('Websocket forwards messages', () async {
    Object? receivedMessage;

    webSocket = TestWebSocket(
      'ws://<local-ip>:8800',
      webSocketChannelConnector: defaultChannelProvider,
      onMessageCallback: (message) {
        receivedMessage = message;
      },
    );

    await webSocket.connect();
    webSocketSink.add('test');
    await Future<void>.delayed(Duration.zero);

    expect(receivedMessage, 'test');
  });

  group('one socket at a time', () {
    late List<WebSocketSink> sinks;
    late List<StreamController<String>> servers;

    Future<WebSocketChannel> newChannelProvider(
      Uri uri, {
      Iterable<String>? protocols,
    }) async {
      final server = StreamController<String>();
      final channel = MockWebSocketChannel();
      final sink = MockWebSocketSink();
      when(() => channel.stream).thenAnswer((_) => server.stream);
      when(() => channel.sink).thenReturn(sink);
      when(() => channel.closeCode).thenReturn(1006);
      when(() => channel.closeReason).thenReturn(null);
      when(() => sink.close(any(), any())).thenAnswer((_) async {});
      servers.add(server);
      sinks.add(sink);
      return channel;
    }

    setUp(() {
      sinks = [];
      servers = [];
    });

    test('connect closes the previous socket', () async {
      final closes = <int?>[];
      webSocket = TestWebSocket(
        'ws://<local-ip>:8800',
        webSocketChannelConnector: newChannelProvider,
        onCloseCallback: (code, _) => closes.add(code),
      );

      await webSocket.connect();
      await webSocket.connect();

      verify(
        () => sinks[0].close(StreamWebSocketCloseCode.disposeOldSocket.value),
      ).called(1);
      verifyNever(() => sinks[1].close(any(), any()));

      // The replaced socket no longer reports to the socket.
      await servers[0].close();
      await Future<void>.delayed(Duration.zero);
      expect(closes, isEmpty);

      await webSocket.disconnect();
      verify(() => sinks[1].close(any(), any())).called(1);
    });

    test('a socket opened after disconnect is closed', () async {
      final opening = Completer<void>();
      webSocket = TestWebSocket(
        'ws://<local-ip>:8800',
        webSocketChannelConnector: (uri, {protocols}) async {
          await opening.future;
          return newChannelProvider(uri, protocols: protocols);
        },
      );

      final connecting = webSocket.connect();
      await webSocket.disconnect();
      opening.complete();

      expect(await connecting, isA<Failure>());
      verify(
        () => sinks.single.close(StreamWebSocketCloseCode.normalClosure.value),
      ).called(1);
    });

    test('a connect after disconnect keeps the socket being opened', () async {
      final opening = Completer<void>();
      webSocket = TestWebSocket(
        'ws://<local-ip>:8800',
        webSocketChannelConnector: (uri, {protocols}) async {
          await opening.future;
          return newChannelProvider(uri, protocols: protocols);
        },
      );

      final connecting = webSocket.connect();
      await webSocket.disconnect();
      // Finds the first connect in progress and relies on it.
      await webSocket.connect();
      opening.complete();

      expect(await connecting, isA<Success<None>>());
      verifyNever(() => sinks.single.close(any(), any()));
    });

    test('a connect while disconnect is closing keeps its socket', () async {
      final closes = <int?>[];
      webSocket = TestWebSocket(
        'ws://<local-ip>:8800',
        webSocketChannelConnector: newChannelProvider,
        onCloseCallback: (code, _) => closes.add(code),
      );
      await webSocket.connect();
      final closing = Completer<void>();
      when(() => sinks[0].close(any(), any())).thenAnswer(
        (_) => closing.future,
      );

      final disconnecting = webSocket.disconnect();
      await webSocket.connect();
      // The old socket finishes closing after the new one is open, and
      // doesn't report to it.
      await servers[0].close();
      await Future<void>.delayed(Duration.zero);
      closing.complete();
      await disconnecting;
      expect(closes, isEmpty);

      verifyNever(() => sinks[1].close(any(), any()));
      webSocket.send('still here');
      verify(() => sinks[1].add('still here')).called(1);

      // The current socket closing still does.
      await servers[1].close();
      await Future<void>.delayed(Duration.zero);
      expect(closes, [1006]);
    });
  });
}

class TestWebSocket extends StreamWebSocket {
  TestWebSocket(
    super.url, {
    required WebSocketChannelConnector webSocketChannelConnector,
    this.onMessageCallback,
    this.onErrorCallback,
    this.onOpenCallback,
    this.onCloseCallback,
  }) : super(webSocketChannelConnector: webSocketChannelConnector);

  void Function(dynamic)? onMessageCallback;
  void Function(Object, [StackTrace?])? onErrorCallback;
  void Function()? onOpenCallback;
  void Function(int?, String?)? onCloseCallback;

  @override
  void onClose(int? closeCode, String? closeReason) {
    onCloseCallback?.call(closeCode, closeReason);
  }

  @override
  void onError(Object error, [StackTrace? stackTrace]) {
    onErrorCallback?.call(error, stackTrace);
  }

  @override
  void onMessage(dynamic message) {
    onMessageCallback?.call(message);
  }

  @override
  void onOpen() {
    onOpenCallback?.call();
  }
}
