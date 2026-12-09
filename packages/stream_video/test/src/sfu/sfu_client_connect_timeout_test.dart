@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/protobuf/video/sfu/signal_rpc/signal.pb.dart'
    as sfu;
import 'package:stream_video/src/call/stats/tracer.dart';
import 'package:stream_video/src/retry/retry_policy.dart';
import 'package:stream_video/src/sfu/sfu_client.dart';

Duration _zero(RetryConfig config, int retryAttempt) => Duration.zero;

const _noDelayPolicy = RetryPolicy(backoff: _zero);

// These tests open real sockets, so they must not initialize the Flutter test
// binding: it replaces every dart:io HttpClient with one that answers 400.
void main() {
  late ServerSocket server;
  late List<Socket> accepted;

  setUp(() async {
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    accepted = [];
  });

  tearDown(() async {
    for (final socket in accepted) {
      socket.destroy();
    }
    await server.close();
  });

  // After a network change the first SFU requests of the new session could
  // wait out the whole 10 s attempt on a connection that never opened, while
  // the call already showed as connected: ICE candidates and mute states went
  // out only on the retry.
  test(
    'retries an attempt whose connection does not open within connectTimeout',
    () async {
      // Accepts TCP but never answers, so the TLS handshake never completes.
      server.listen(accepted.add);

      final client = SfuClient(
        baseUrl: 'https://127.0.0.1:${server.port}',
        sfuToken: 'test-token',
        sessionSeq: 0,
        tracer: Tracer(null),
        retryPolicy: _noDelayPolicy,
        rpcTimeout: const Duration(seconds: 10),
        rpcMaxRetries: 2,
        connectTimeout: const Duration(milliseconds: 200),
      );

      final stopwatch = Stopwatch()..start();
      final result = await client.sendAnswer(sfu.SendAnswerRequest());
      stopwatch.stop();

      expect(result.isFailure, isTrue);
      expect(
        accepted,
        hasLength(2),
        reason: 'each attempt must open its own connection',
      );
      expect(
        stopwatch.elapsed,
        lessThan(const Duration(seconds: 3)),
        reason: 'attempts must give up at connectTimeout, not rpcTimeout',
      );
    },
  );

  test('closes the connection of an attempt that times out', () async {
    // Reads the request and never responds.
    final closedByClient = Completer<void>();
    server.listen((socket) {
      accepted.add(socket);
      socket.listen(
        (_) {},
        onDone: closedByClient.complete,
        onError: (Object _) => closedByClient.complete(),
      );
    });

    final client = SfuClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      sfuToken: 'test-token',
      sessionSeq: 0,
      tracer: Tracer(null),
      retryPolicy: _noDelayPolicy,
      rpcTimeout: const Duration(milliseconds: 300),
      rpcMaxRetries: 1,
    );

    final result = await client.sendAnswer(sfu.SendAnswerRequest());

    expect(result.isFailure, isTrue);
    expect(accepted, hasLength(1));
    // Left open, the abandoned request would hold its connection until the
    // operating system gave up on it.
    await expectLater(
      closedByClient.future.timeout(const Duration(seconds: 2)),
      completes,
    );
  });

  test('reads the connect timeout from RetryConfig', () {
    SfuClient clientWith(RetryConfig config) => SfuClient(
      baseUrl: 'http://localhost:0',
      sfuToken: 'test-token',
      sessionSeq: 0,
      tracer: Tracer(null),
      retryPolicy: RetryPolicy(config: config),
    );

    expect(
      clientWith(const RetryConfig()).connectTimeout,
      const Duration(seconds: 4),
    );
    expect(
      clientWith(
        const RetryConfig(sfuConnectTimeout: Duration(seconds: 2)),
      ).connectTimeout,
      const Duration(seconds: 2),
    );
  });
}
