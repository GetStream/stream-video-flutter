import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart';

import '../../../globals.dart';
import '../../../protobuf/video/sfu/event/events.pb.dart' as sfu_events;
import '../../../stream_video.dart';
import '../../errors/stream_video_exception_composer.dart';
import '../../ws/ws.dart' show StreamVideoCloseCode;
import '../data/events/sfu_events.dart';
import 'sfu_message_codec.dart';

const _tag = 'SV:Sfu-WS';

/// How long an SFU connection attempt may take before it is given up.
///
/// Well inside the SFU's fast-reconnect window, so an unanswered upgrade
/// still leaves time to rejoin; JS and Android use the same.
@visibleForTesting
const sfuConnectTimeout = Duration(seconds: 5);

class SfuWebSocket {
  factory SfuWebSocket({
    required int sessionSeq,
    required String sessionId,
    required String cid,
    required String userId,
    required String apiKey,
    required String sfuUrl,
    required String sfuWsEndpoint,
    Iterable<String>? protocols,
    @visibleForTesting WebSocketProvider? wsProvider,
  }) {
    final tag = '$_tag-$sessionSeq';
    streamLog.i(tag, () => '<factory> sessionId: $sessionId');

    final sfuUri = Uri.parse(sfuUrl);
    streamLog.i(tag, () => '<factory> sfuUri: $sfuUri');

    final String wsEndpoint;
    if (sfuUri.host.startsWith('localhost') ||
        sfuUri.host.startsWith('127.0.0.1') ||
        sfuUri.host.startsWith('192.')) {
      wsEndpoint = 'ws://${sfuUri.host}:3031/ws';
    } else {
      wsEndpoint = sfuUri
          .replace(
            scheme: 'wss',
            path: '/ws',
          )
          .toString();
    }

    final finalWsEndpoint =
        // ignore: parameter_assignments
        '$sfuWsEndpoint?X-Stream-Client=${Uri.encodeQueryComponent(xStreamClientHeader)}&attempt=${++sessionSeq}&cid=$cid&user_id=$userId&api_key=$apiKey&user_session_id=$sessionId';
    streamLog.i(tag, () => '<factory> wsEndpoint: $wsEndpoint');
    streamLog.i(tag, () => '<factory> sfuWsEndpoint: $sfuWsEndpoint');
    streamLog.i(tag, () => '<factory> finalWsEndpoint: $finalWsEndpoint');

    return SfuWebSocket._(
      sessionSeq: sessionSeq,
      sessionId: sessionId,
      url: finalWsEndpoint,
      protocols: protocols,
      wsProvider: wsProvider,
    );
  }

  SfuWebSocket._({
    required this.sessionSeq,
    required this.sessionId,
    required this.url,
    Iterable<String>? protocols,
    WebSocketProvider? wsProvider,
  }) {
    _logger.i(() => '<init> sessionId: $sessionId');
    _client = _SfuWebSocketClient(
      tag: '$_tag-$sessionSeq',
      wsProvider: wsProvider,
      optionsProvider: (_) => WebSocketOptions(
        url: url,
        protocols: protocols,
        connectTimeout: sfuConnectTimeout,
      ),
      messageCodec: const SfuMessageCodec(),
      pingRequestBuilder: ([_]) => SfuWsRequest(
        sfu_events.SfuRequest(
          healthCheckRequest: sfu_events.HealthCheckRequest(),
        ),
      ),
    );
    _client.connectionState.listen(_onConnectionStateChanged);
    _client.events.listen(_onWsEvent);
  }

  late final _logger = taggedLogger(tag: '$_tag-$sessionSeq');

  final int sessionSeq;
  final String sessionId;
  final String url;

  late final StreamWebSocketClient _client;

  /// The underlying socket client.
  ///
  /// Exposed so tests can drive its connection state directly — they never
  /// establish a real socket.
  @visibleForTesting
  StreamWebSocketClient get client => _client;

  SharedEmitter<SfuEvent> get events => _events;
  final _events = MutableSharedEmitter<SfuEvent>();

  bool get isConnected => _client.connectionState.value.isConnected;

  Future<Result<None>> connect() async {
    _logger.i(
      () => '[connect] connectionState: ${_client.connectionState.value}',
    );
    await _open();
    return _openResult('connect');
  }

  Future<Result<None>> disconnect([
    CloseCode? closeCode,
    String? closeReason,
  ]) async {
    _logger.i(
      () => '[disconnect] closeCode: $closeCode, closeReason: $closeReason',
    );
    if (_client.connectionState.value is Disconnected) {
      _logger.d(() => '[disconnect] rejected (already disconnected)');
      return const Result.success(none);
    }
    await _client.disconnect(
      closeCode: closeCode ?? CloseCode.normalClosure,
      source: closeCode != null
          ? const DisconnectionSource.systemInitiated()
          : const DisconnectionSource.userInitiated(),
    );
    return const Result.success(none);
  }

  /// Closes the socket the way a missed pong does: the SFU keeps the session
  /// for a fast reconnect, and [events] reports a reconnectable
  /// [SfuSocketDisconnected].
  @internal
  void simulateConnectionLoss() {
    _logger.i(() => '[simulateConnectionLoss] no args');
    _client.onUnhealthy();
  }

  Future<Result<None>> recreate() async {
    _logger.i(() => '[recreate] no args');
    await _client.disconnect(
      closeCode: StreamVideoCloseCode.disposeOldSocket,
      source: const DisconnectionSource.systemInitiated(),
    );

    // A socket that was already closing keeps its own closure, which
    // disconnect() does not wait for.
    await _client.connectionState
        .firstWhere((s) => s is Disconnected)
        .timeout(const Duration(seconds: 10))
        .catchError((_) => _client.connectionState.value);

    await _open();
    return _openResult('recreate');
  }

  /// Starts a connection attempt and returns once it has settled.
  ///
  /// Settled is the state leaving [Connecting], not `connect()` returning.
  /// That future follows the handshake, and a handshake to a host the network
  /// cannot reach answers only when the OS gives up on it — long after core's
  /// connect timeout has closed the attempt and moved the state on. Waiting on
  /// it held a reconnect that had nothing left to wait for.
  Future<void> _open() {
    final attempt = _client.connect();
    // A state closed under it, by a dispose, settles it too.
    final settled = _client.connectionState
        .firstWhere((s) => s is! Connecting)
        .then<void>((_) {}, onError: (_) {});

    // A connect that throws still throws; a handshake that never answers no
    // longer holds the caller once the state has moved on.
    return Future.any([attempt, settled]);
  }

  /// What the `connect()` that just returned amounted to.
  ///
  /// Core never throws from `connect()`: an attempt that fails is recorded in
  /// the connection state instead, which has already moved to [Disconnecting]
  /// or [Disconnected] by the time the future completes. On web the socket
  /// error lands inside that same call. Reading the state is the only way to
  /// tell a socket that opened from one that did not — and `connect()` also
  /// returns without opening anything while a previous socket is still
  /// closing, which reads the same way.
  Result<None> _openResult(String operation) {
    final state = _client.connectionState.value;
    if (state is! Disconnecting && state is! Disconnected) {
      return const Result.success(none);
    }

    _logger.w(() => '[$operation] socket did not open, state: $state');
    return Result.failure(
      StreamVideoException(message: 'SFU WS did not open (state: $state)'),
    );
  }

  /// Waits for the SFU to answer a join request just sent on this socket.
  ///
  /// Settles on whichever comes first: the [SfuJoinResponseEvent], an
  /// [SfuErrorEvent], the socket going down, or [timeLimit]. A socket that
  /// drops while the request is in flight takes the answer with it, so waiting
  /// out [timeLimit] after that would only burn the time a reconnect has left.
  ///
  /// Call it straight after sending the request, before anything is awaited,
  /// so the answer cannot arrive unobserved.
  Future<Result<SfuJoinResponseEvent>> waitForJoinResponse({
    required Duration timeLimit,
  }) {
    final completer = Completer<Result<SfuJoinResponseEvent>>();
    void settle(Result<SfuJoinResponseEvent> result) {
      if (!completer.isCompleted) completer.complete(result);
    }

    final eventSubscription = _events.listen((event) {
      if (event is SfuJoinResponseEvent) {
        settle(Result.success(event));
      } else if (event is SfuErrorEvent) {
        settle(failureWithError(event.error.message, cause: event.error));
      }
    });

    // The state replays its current value, so a socket already down settles
    // this at once. The close settles a turn later, so an error the SFU sent
    // just before closing is the failure reported.
    final stateSubscription = _client.connectionState.listen((state) {
      if (state is Disconnecting || state is Disconnected) {
        Timer.run(
          () => settle(
            failureWithError('SFU WS closed before the join response'),
          ),
        );
      }
    });

    final timer = Timer(timeLimit, () {
      settle(
        failureWithError(
          'No join response within ${timeLimit.inMilliseconds}ms',
          cause: TimeoutException('No join response', timeLimit),
        ),
      );
    });

    return completer.future.whenComplete(() {
      timer.cancel();
      unawaited(eventSubscription.cancel());
      unawaited(stateSubscription.cancel());
    });
  }

  void leave({String? sessionId, String? reason}) {
    _logger.d(() => '[leave] no args');
    send(
      sfu_events.SfuRequest(
        leaveCallRequest: sfu_events.LeaveCallRequest(
          sessionId: sessionId,
          reason: reason,
        ),
      ),
    );
  }

  void sendPing() {
    _logger.v(() => '[sendPing] no args');
    send(
      sfu_events.SfuRequest(
        healthCheckRequest: sfu_events.HealthCheckRequest(),
      ),
    );
  }

  /// Sends [message], failing when there is no open socket to carry it.
  Result<void> send(sfu_events.SfuRequest message) {
    _logger.v(() => '[send] message: $message');

    if (_client.connectionState.value is Initialized) {
      _logger.w(() => '[send] rejected (connection not opened)');
      return failureWithError('SFU WS not opened');
    }

    return _client.send(SfuWsRequest(message));
  }

  void _onWsEvent(WsEvent wsEvent) {
    if (wsEvent is! SfuWsEvent) return;
    _events.emit(wsEvent.event);
  }

  void _onConnectionStateChanged(WebSocketConnectionState state) {
    _logger.d(() => '[onConnectionStateChanged] state: $state');
    switch (state) {
      case Authenticating():
        _events.emit(SfuSocketConnected(sessionId: sessionId, url: url));
      case Disconnected(:final source):
        _handleDisconnected(source);
      default:
        break;
    }
  }

  void _handleDisconnected(DisconnectionSource source) {
    switch (source) {
      case ServerInitiated(:final error?):
        // A bare closure — the socket closed with a code and a reason, with no
        // error underneath it — is a plain disconnection. Everything else
        // failed the connection: a server verdict, a transport error the
        // closure wraps, or an SDK-side failure.
        if (error case StreamNetworkException(cause: null, :final closeCode)) {
          _events.emit(
            SfuSocketDisconnected(
              sessionId: sessionId,
              url: url,
              reason: DisconnectionReason(
                closeCode: closeCode == 0 ? null : closeCode,
                closeReason: error.message,
                isReconnectable: source.isReconnectable,
              ),
            ),
          );
        } else {
          _events.emit(
            SfuSocketFailed(
              sessionId: sessionId,
              url: url,
              isReconnectable: source.isReconnectable,
              error: StreamVideoExceptions.compose(error),
            ),
          );
        }
      case UnHealthyConnection():
        _events.emit(
          SfuSocketDisconnected(
            sessionId: sessionId,
            url: url,
            reason: DisconnectionReason(
              closeReason: 'Unhealthy connection',
              isReconnectable: source.isReconnectable,
            ),
          ),
        );
      case ConnectTimeout():
        _events.emit(
          SfuSocketDisconnected(
            sessionId: sessionId,
            url: url,
            reason: DisconnectionReason(
              closeReason: 'Connection attempt timed out',
              isReconnectable: source.isReconnectable,
            ),
          ),
        );
      case AuthenticationFailed():
        _events.emit(
          SfuSocketFailed(
            sessionId: sessionId,
            url: url,
            isReconnectable: source.isReconnectable,
            error: StreamVideoExceptions.compose(
              source.error ?? 'SFU WS authentication failed',
            ),
          ),
        );
      // Core closes a socket that reported an error this way. A recreate
      // closes as `SystemInitiated` too, but without an error, so it falls
      // through to the arm below.
      case SystemInitiated(:final error?):
        _events.emit(
          SfuSocketFailed(
            sessionId: sessionId,
            url: url,
            isReconnectable: source.isReconnectable,
            error: StreamVideoExceptions.compose(error),
          ),
        );
      // A close this SDK asked for is not news for the call to act on:
      // `UserInitiated` is a leave, an error-free `SystemInitiated` a recreate.
      //
      // `ServerInitiated` is listed only to keep the switch exhaustive — the
      // first arm matches it whenever it carries an error, and core builds it
      // no other way. Should that change, a reasonless server closure would
      // land here and be suppressed, which `isReconnectable` calls worth
      // recovering — so it would need an arm of its own rather than this one.
      case UserInitiated() || SystemInitiated() || ServerInitiated():
        break;
    }
  }
}

class _SfuWebSocketClient extends StreamWebSocketClient {
  _SfuWebSocketClient({
    required super.optionsProvider,
    required super.messageCodec,
    required super.pingRequestBuilder,
    required super.tag,
    super.wsProvider,
  });

  @override
  // ignore: unnecessary_overrides
  Future<void> dispose() => super.dispose();

  @override
  void onUnhealthy() {
    // Use a connection-unhealthy code on missed pong, not [CloseCode.normalClosure],
    // so the SFU keeps this participant/session alive for a fast reconnect.
    // Normal closure would have the SFU treat it as a leave and release resources.
    unawaited(
      disconnect(
        closeCode: StreamVideoCloseCode.connectionUnhealthy,
        source: const DisconnectionSource.unHealthyConnection(),
      ),
    );
  }
}
