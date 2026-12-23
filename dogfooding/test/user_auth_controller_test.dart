import 'dart:convert';

import 'package:flutter_dogfooding/app/user_auth_controller.dart';
import 'package:flutter_dogfooding/core/model/environment.dart';
import 'package:flutter_dogfooding/core/model/user_credentials.dart';
import 'package:flutter_dogfooding/core/repos/app_preferences.dart';
import 'package:flutter_dogfooding/core/repos/token_service.dart';
import 'package:flutter_dogfooding/core/repos/user_auth_repository.dart';
import 'package:flutter_dogfooding/core/repos/user_chat_repository.dart';
import 'package:flutter_dogfooding/di/injector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart'
    show StreamChatClient;
import 'package:stream_video_flutter/stream_video_flutter.dart';

final _token =
    [
          '{"alg":"HS256","typ":"JWT"}',
          '{"user_id":"alice"}',
          'signature',
        ]
        .map((part) => base64Url.encode(utf8.encode(part)).replaceAll('=', ''))
        .join('.');

class _FakeTokenService extends Fake implements TokenService {
  @override
  Future<TokenResponse> loadToken({
    required String userId,
    required Environment environment,
    Duration? expiresIn,
  }) async => TokenResponse(_token, 'api-key');
}

class _FakeAuthRepository extends Fake implements UserAuthRepository {
  Result<None> logoutResult = const Result.success(none);

  @override
  UserType get currentUserType => UserType.regular;

  @override
  Future<UserCredentials> login() async => UserCredentials(
    token: UserToken(_token),
    userInfo: const UserInfo(id: 'alice', name: 'Alice'),
  );

  @override
  Future<Result<None>> logout() async => logoutResult;
}

// ignore: subtype_of_sealed_class, missing_override_of_must_be_overridden
class _FakeStreamVideo extends Fake implements StreamVideo {}

class _FakeChatClient extends Fake implements StreamChatClient {}

class _FakeChatRepository extends Fake implements UserChatRepository {}

void main() {
  late _FakeAuthRepository repository;
  late AppPreferences preferences;
  late UserAuthController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = AppPreferences(prefs: await SharedPreferences.getInstance());
    repository = _FakeAuthRepository();
    locator
      ..registerFactoryParam<UserAuthRepository, User, TokenResponse>(
        (_, _) => repository,
      )
      ..registerSingleton<StreamVideo>(_FakeStreamVideo())
      ..registerSingleton<StreamChatClient>(_FakeChatClient())
      ..registerSingleton<UserChatRepository>(_FakeChatRepository());
    controller = UserAuthController(
      prefs: preferences,
      tokenService: _FakeTokenService(),
    );
    await controller.login(const User(id: 'alice'), Environment.pronto);
  });

  tearDown(() async {
    controller.dispose();
    await locator.reset();
  });

  test('a failed logout keeps the user logged in', () async {
    repository.logoutResult = failureWithError('offline');

    final result = await controller.logout();

    expect(result.isFailure, isTrue);
    expect(controller.currentUser?.id, 'alice');
    expect(preferences.userCredentials, isNotNull);
    expect(locator.isRegistered<StreamVideo>(), isTrue);
  });

  test('a failed logout can be retried', () async {
    repository.logoutResult = failureWithError('offline');
    await controller.logout();
    repository.logoutResult = const Result.success(none);

    final result = await controller.logout();

    expect(result.isSuccess, isTrue);
    expect(controller.currentUser, isNull);
    expect(preferences.userCredentials, isNull);
    expect(locator.isRegistered<StreamVideo>(), isFalse);
  });

  test('a forced logout logs the user out although it failed', () async {
    repository.logoutResult = failureWithError('offline');

    final result = await controller.logout(force: true);

    expect(result.isSuccess, isTrue);
    expect(controller.currentUser, isNull);
    expect(preferences.userCredentials, isNull);
  });

  test('overlapping logouts log the user out once', () async {
    final results = await Future.wait([
      controller.logout(),
      controller.logout(force: true),
    ]);

    expect(results.every((result) => result.isSuccess), isTrue);
    expect(controller.currentUser, isNull);
  });
}
