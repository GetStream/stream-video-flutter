import 'package:flutter/cupertino.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart' hide Result, User;
import 'package:stream_video_flutter/stream_video_flutter.dart';

import '../core/model/environment.dart';
import '../core/model/user_credentials.dart';
import '../core/repos/app_preferences.dart';
import '../core/repos/token_service.dart';
import '../core/repos/user_auth_repository.dart';
import '../core/repos/user_chat_repository.dart';
import '../di/injector.dart';

/// A controller that handles user authentication.
///
/// This controller is used to handle user authentication. It is used to login
/// users, logout users, and get the current user.
///
/// This controller is also used to keep track of the current user. It will
/// notify listeners when the current user changes.
///
/// see also:
///
///  * [UserAuthRepository], which is used to handle the actual authentication
///  logic.
///  * [AppPreferences], which is used to store the user credentials.
class UserAuthController extends ChangeNotifier {
  UserAuthController({
    required AppPreferences prefs,
    required TokenService tokenService,
  }) : _prefs = prefs,
       _tokenService = tokenService;

  final AppPreferences _prefs;
  final TokenService _tokenService;

  UserAuthRepository? _authRepo;

  /// Returns the current user if they are logged in, or null if they are not.
  UserInfo? get currentUser => _currentUser;
  UserInfo? _currentUser;

  /// Logs in the given [user] and returns the user credentials.
  Future<UserCredentials> login(User user, Environment environment) async {
    final tokenResponse = await _tokenService.loadToken(
      userId: user.id,
      environment: environment,
    );

    final effectiveUser = _withTokenUserId(user, tokenResponse.token);

    await _prefs.setEnvironment(environment);
    await _prefs.setApiKey(tokenResponse.apiKey);

    _authRepo ??= locator.get<UserAuthRepository>(
      param1: effectiveUser,
      param2: tokenResponse,
    );
    final credentials = await _authRepo!.login();
    _currentUser = credentials.userInfo;

    // Store the user credentials if the user is not anonymous.
    if (_authRepo!.currentUserType != UserType.anonymous) {
      await _prefs.setUserCredentials(credentials);
    }

    notifyListeners();
    return credentials;
  }

  /// Logs out the current user.
  ///
  /// If that fails, the user stays logged in but is disconnected, and logging
  /// out again retries. If [force] is true, the user is logged out anyway.
  Future<Result<None>> logout({bool force = false}) async {
    final authRepo = _authRepo;
    if (authRepo != null) {
      final result = await authRepo.logout();
      // Another logout finished first.
      if (_authRepo != authRepo) return const Result.success(none);
      if (result.isFailure && !force) return result;
      _authRepo = null;

      // Unregister the video client.
      locator.unregister<StreamVideo>(
        disposingFunction: (_) => StreamVideo.reset(),
      );

      locator.unregister<StreamChatClient>();
      locator.unregister<UserChatRepository>();
    }

    _currentUser = null;
    await _prefs.clearUserCredentials();
    notifyListeners();
    return const Result.success(none);
  }
}

/// Returns [user] with its id replaced by the `user_id` the [token] was issued
/// for, when the two disagree.
User _withTokenUserId(User user, String token) {
  final String tokenUserId;
  try {
    tokenUserId = UserToken(token).userId;
  } catch (e) {
    debugPrint('Could not read the user id from the token: $e');
    return user;
  }

  if (tokenUserId.isEmpty || tokenUserId == user.id) return user;

  debugPrint(
    'The token is issued for "$tokenUserId" but the login id is "${user.id}". '
    'Continuing as "$tokenUserId".',
  );

  return User(
    id: tokenUserId,
    type: user.type,
    // `name` falls back to the id, so the name the login actually carried is
    // read off `originalName` — otherwise the old id would become the name.
    name: user.originalName ?? tokenUserId,
    image: user.image,
    role: user.role,
    teams: user.teams,
    custom: user.custom,
  );
}
