// 🎯 Dart imports:
import 'dart:async';

// 📦 Package imports:
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_video_flutter/stream_video_flutter.dart'
    show taggedLogger;

// 🌎 Project imports:
import '../../utils/consts.dart';
import '../model/environment.dart';
import 'token_service.dart';

class UserChatRepository {
  UserChatRepository({
    required this.chatClient,
    required this.tokenService,
  });

  final StreamChatClient chatClient;
  final TokenService tokenService;

  final _logger = taggedLogger(tag: 'SV:Dogfooding:UserChatRepository');

  /// The channels [createChannel] watched, by cid, until the user disconnects.
  final _watchedChannels = <String, Channel>{};
  StreamSubscription<Event>? _connectionRecoveredSubscription;

  OwnUser? get currentUser => chatClient.state.currentUser;

  Future<OwnUser> connectUser(User user, Environment environment) {
    return chatClient.connectUserWithProvider(
      user,
      TokenProvider.dynamic(
        (userId) => tokenService
            .loadToken(userId: userId, environment: environment)
            .then((response) => UserToken(response.token)),
      ),
    );
  }

  Future<void> disconnectUser() {
    _watchedChannels.clear();
    _connectionRecoveredSubscription?.cancel();
    _connectionRecoveredSubscription = null;
    return chatClient.disconnectUser();
  }

  /// Watches the call's chat channel and keeps it watched across reconnects.
  Future<Channel> createChannel(
    String channelId,
    Environment environment,
  ) async {
    final channel = chatClient.channel(
      messageChannelTypeFor(environment),
      id: channelId,
    );
    await channel.watch();

    final cid = channel.cid;
    if (cid != null) _watchedChannels[cid] = channel;
    _connectionRecoveredSubscription ??= chatClient
        .on(EventType.connectionRecovered)
        .listen((_) => _rewatchChannels());

    return channel;
  }

  // A channel watch is bound to the chat websocket connection id, and
  // StreamChatCore disables the client-level state recovery. After a reconnect
  // (a network blip, or the tab coming back after StreamChatCore closed the
  // socket in the background) nothing re-watches the channel, so new messages
  // silently stop reaching the device.
  Future<void> _rewatchChannels() async {
    for (final channel in [..._watchedChannels.values]) {
      try {
        await channel.watch();
      } catch (e) {
        _logger.e(
          () =>
              'Failed to re-watch chat channel ${channel.cid} after reconnect: $e',
        );
      }
    }
  }
}
