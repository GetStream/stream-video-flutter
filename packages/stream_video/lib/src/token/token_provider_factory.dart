import 'package:http/http.dart' as http;
import 'package:stream_core/stream_core.dart';

import '../errors/stream_video_exception_composer.dart';
import '../errors/transport_failure.dart'
    if (dart.library.io) '../errors/transport_failure_io.dart';
import '../models/models.dart';
import 'token.dart';
import 'token_manager_extension.dart';

/// Creates a server-side guest user, returning its data and access token.
///
/// Internal to the SDK — this file is deliberately not exported from the
/// package barrel.
typedef GuestUserCreator =
    Future<Result<GuestCreatedData>> Function({
      required String id,
      String? name,
      String? image,
      required Map<String, Object> custom,
    });

/// Builds the token provider for a [UserType.regular] or [UserType.anonymous]
/// [user] from the [userToken] and [tokenLoader] combination.
///
/// Guests have no provider until the server assigns their identity: their
/// manager starts as [TokenManager.unconfigured] and is configured by
/// [establishGuestSession] once the guest is created.
TokenProvider buildTokenProvider(
  User user, {
  String? userToken,
  TokenLoader? tokenLoader,
}) {
  return switch (user.type) {
    UserType.regular => _regularTokenProvider(userToken, tokenLoader),
    // An anonymous token may carry a caller-supplied JWT (e.g. a
    // call-restricted token granting access to a closed livestream). Its
    // `user_id` claim must be [User.anonymousUserId].
    UserType.anonymous => TokenProvider.static(
      UserToken.anonymous(rawValue: userToken ?? ''),
    ),
    UserType.guest => throw ArgumentError(
      'Guest users have no token provider until the server assigns their '
      'identity — use establishGuestSession',
    ),
  };
}

/// Creates the server-side guest for [user] and points [tokenManager] at the
/// assigned identity, loading tokens from a static provider holding the
/// guest's access token. Guest tokens use a static provider and can't be refreshed.
///
/// [onGuestUserUpdated] receives the server-assigned guest user, and is not
/// called for a guest whose access token cannot be parsed: the client keeps
/// the identity it asked for, so a retry creates the guest it meant to.
Future<Result<UserToken>> establishGuestSession({
  required TokenManager tokenManager,
  required User user,
  required GuestUserCreator createGuest,
  required void Function(User updatedUser) onGuestUserUpdated,
}) async {
  final result = await createGuest(
    id: user.id,
    name: user.originalName,
    image: user.image,
    custom: {
      for (final MapEntry(:key, :value) in user.custom.entries)
        if (value != null) key: value,
    },
  );

  if (result is! Success<GuestCreatedData>) return result as Failure;

  // Parsed before anything is handed over: a token that cannot be read leaves
  // neither the client nor the manager holding the created guest's identity.
  final UserToken token;
  try {
    token = UserToken(result.data.accessToken);
  } catch (e, stk) {
    return Result.failure(StreamVideoExceptions.compose(e, stk), stk);
  }

  final updatedInfo = result.data.user.toUserInfo();
  onGuestUserUpdated(
    User(
      id: updatedInfo.id,
      name: updatedInfo.name.isEmpty ? null : updatedInfo.name,
      image: updatedInfo.image,
      role: updatedInfo.role,
      teams: updatedInfo.teams,
      custom: updatedInfo.extraData,
      type: user.type,
    ),
  );

  tokenManager.setTokenProvider(
    token.userId,
    tokenProvider: TokenProvider.static(token),
  );

  return tokenManager.getTokenAsResult();
}

/// Builds the token provider for a regular user from the [userToken] and
/// [tokenLoader] combination.
TokenProvider _regularTokenProvider(
  String? userToken,
  TokenLoader? tokenLoader,
) {
  if (tokenLoader != null) {
    // When both are provided, the token is served on the first load and
    // the loader takes over once it expires.
    var initialToken = userToken?.let(UserToken.new);
    return TokenProvider.dynamic((userId) async {
      final token = initialToken;
      if (token != null) {
        initialToken = null;
        return token;
      }
      return UserToken(await _loadToken(tokenLoader, userId));
    });
  }
  if (userToken != null) {
    return TokenProvider.static(UserToken(userToken));
  }
  throw ArgumentError('Either `userToken` or `tokenLoader` must be set');
}

// Reports a [tokenLoader] that failed on the network with a
// [StreamNetworkException]. The [TokenManager] takes an error it does not know
// for refused credentials, which are not retried.
Future<String> _loadToken(TokenLoader tokenLoader, String userId) async {
  try {
    return await tokenLoader(userId);
  } catch (e, stk) {
    final isNetworkFailure =
        e is http.ClientException || platformTransportFailureOf(e) != null;
    if (!isNetworkFailure) rethrow;

    Error.throwWithStackTrace(
      StreamNetworkException(
        message: 'The token loader failed on the network',
        cause: e,
      ),
      stk,
    );
  }
}
