import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_video/src/coordinator/retry/coordinator_client_retry.dart';
import 'package:stream_video/src/token/token_manager.dart';
import 'package:stream_video/stream_video.dart';

import '../../test_helpers.dart';

class _MockTokenManager extends Mock implements TokenManager {}

final _callCid = StreamCallCid.from(
  type: StreamCallType.liveStream(),
  id: 'call-id',
);

final _request = ReportHLSStatsRequest(
  statsToken: 'stats-token',
  callSessionId: 'call-session',
  unifiedSessionId: 'unified',
  userSessionId: 'user-session',
  sdk: 'stream-video-flutter',
  sdkVersion: '1.0.0',
  // ignore: deprecated_member_use_from_same_package, required field
  timestamp: 0,
  type: ReportHLSStatsRequestTypeEnum.started,
);

Result<None> _httpError(int status) => Result.failure(
  VideoErrorWithCause(
    message: 'failed',
    cause: ApiException(status, 'HTTP $status'),
  ),
);

void main() {
  late MockCoordinatorClient delegate;
  late _MockTokenManager tokenManager;
  late CoordinatorClientRetry client;

  setUpAll(() {
    registerFallbackValue(_callCid);
    registerFallbackValue(_request);
  });

  setUp(() {
    delegate = MockCoordinatorClient();
    tokenManager = _MockTokenManager();
    when(() => tokenManager.refreshToken()).thenAnswer(
      (_) async => Result.success(UserToken.anonymous()),
    );
    client = CoordinatorClientRetry(
      delegate: delegate,
      retryPolicy: const RetryPolicy(),
      tokenManager: tokenManager,
    );
  });

  Future<Result<None>> report() =>
      client.reportHlsStats(callCid: _callCid, request: _request);

  void answerWith(List<Result<None>> answers) {
    when(
      () => delegate.reportHlsStats(
        callCid: any(named: 'callCid'),
        request: any(named: 'request'),
      ),
    ).thenAnswer((_) async => answers.removeAt(0));
  }

  void verifySent(int times) => verify(
    () => delegate.reportHlsStats(callCid: _callCid, request: _request),
  ).called(times);

  test('an HLS stats report refused with 401 goes out again with a refreshed '
      'token', () async {
    answerWith([_httpError(401), const Result.success(none)]);

    final result = await report();

    expect(result.isSuccess, isTrue);
    verify(() => tokenManager.refreshToken()).called(1);
    verifySent(2);
  });

  test('an HLS stats report refused with 401 twice is not sent a third '
      'time', () async {
    answerWith([_httpError(401), _httpError(401), const Result.success(none)]);

    final result = await report();

    expect(result.isFailure, isTrue);
    verify(() => tokenManager.refreshToken()).called(1);
    verifySent(2);
  });

  test('an HLS stats report that failed with 500 is left to the reporter to '
      'retry', () async {
    answerWith([_httpError(500), const Result.success(none)]);

    final result = await report();

    expect(result.isFailure, isTrue);
    verifyNever(() => tokenManager.refreshToken());
    verifySent(1);
  });
}
