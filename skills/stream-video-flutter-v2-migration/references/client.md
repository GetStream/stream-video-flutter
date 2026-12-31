# Client set-up

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

### Users

`User` and `UserType` have a new shape:

| 1.x                                                    | 2.0                                          |
| ------------------------------------------------------ | -------------------------------------------- |
| `User.regular(userId: 'alice', name: n, extraData: e)` | `User(id: 'alice', name: n, custom: e)`      |
| `User(info: UserInfo(id: 'alice'))`                    | `User(id: 'alice')`                          |
| `User.guest(userId: 'guest')`                          | `User.guest('guest', name: n, image: i)`     |
| `User.anonymous(userId: '!anon')`                      | `User.anonymous()`                           |
| `user.info`                                            | `user.toUserInfo()`, or the fields on `user` |
| `user.extraData`                                       | `user.custom`                                |
| `UserType.authenticated`                               | `UserType.regular`                           |

After the upgrade, `dart fix` migrates `User.regular`. Change the others by hand.

**Behaviour changes**

- `user.name` is a non-null `String` and returns the user's `id` when no name was given. In 1.x a `User.regular` without a name had an empty name. Read `user.originalName` to tell whether a name was set.

### Tokens

- `UserToken.jwt(rawValue)` is now `UserToken(rawValue)`. `UserToken.anonymous({userId})` takes `rawValue` instead.
- The `userToken` and `tokenLoader` parameters of `StreamVideo` are unchanged: a `String`, and a function that returns a `Future<String>`.
- `TokenProvider` is no longer exported. Pass `userToken`, `tokenLoader` and `onTokenUpdated` to `StreamVideo` instead.

**Behaviour changes**

- A `userToken` without a `user_id` claim, or one that is not a JWT, still makes the `StreamVideo` constructor throw, now with an `ArgumentError` or a `FormatException`. Update a `catch` that names the 1.x error type.
- A token whose `user_id` is not the client's user is rejected by the SDK itself, without being sent to the server, and the client does not connect with it.
- A token whose `exp` claim has passed is replaced through `tokenLoader` before it is used. The loader can therefore run more often. As in 1.x, it also runs when the client is created, even with `autoConnect: false`.
- `onTokenUpdated` is no longer awaited. An `async` callback still compiles, but the SDK may use the token before the callback has stored it. With a `userToken`, it now fires just after the constructor returns, not inside it.
- A `tokenLoader` that throws ends the connection as an authentication failure, unless it threw because the network failed: a `TimeoutException`, a `SocketException`, an `HttpException`, a TLS error, the `ClientException` of `package:http`, or a `DioException` for a timeout or a connection error. Those are retried. A loader that wraps them in an exception of its own ends the connection, so let them through. In 1.x the connection kept retrying whatever the error.
- `User.anonymous()` with a `userToken` whose `user_id` is not `!anon` throws in the constructor. 1.x ignored the token.

### Creating the client

`failIfSingletonExists` is replaced by `onInstanceReplaced`. Creating a second client still throws unless you pass it:

```dart
// 1.x
StreamVideo(apiKey, user: user, userToken: token, failIfSingletonExists: false);

// 2.0
StreamVideo(
  apiKey,
  user: user,
  userToken: token,
  onInstanceReplaced: (previous) => previous.disconnect(),
);
```

Other changes to the constructor and its options:

- `StreamVideo.create(precacheGenericSdps:)` is removed. Delete the argument.
- `StreamVideoOptions.androidAudioConfiguration` is removed. Pass `audioConfigurationPolicy: AudioConfigurationPolicy.custom(androidConfiguration: ...)`.
- `StreamVideoOptions.audioConfigurationPolicy` is not nullable. Leave it out instead of passing `null`.
- `RetryConfig.callRejoinTimeout` is removed. Use `CallPreferences.networkAvailabilityTimeout`.

**Behaviour changes**

- With `failIfSingletonExists: false`, 1.x disconnected the client it replaced. 2.0 does nothing with it: it stays connected, with its calls joined and its push device registered, unless your `onInstanceReplaced` callback disconnects or disposes it. The callback is not awaited.
- `StreamVideo.create` no longer sets up logging, so a client built with it, typically the one in a background isolate, logs nothing. Call `StreamVideo.configureLogging` before it:

  ```dart
  StreamVideo.configureLogging(priority: Priority.info);
  final client = StreamVideo.create(apiKey, user: user, userToken: token);
  ```

### Connecting, disconnecting and disposing

**Behaviour changes**

- `dispose()` now leaves and disposes every call the client tracks, and cancels an outgoing call that still rings. In 1.x it left the calls alone.
- `dispose()` keeps the push device registered, as in 1.x. Now that it also leaves the calls it can look like a log out, but do not log a user out with `dispose()` alone, or their calls keep ringing on the device. Log out with `disconnect()` and check its result: it fails when the push device could not be unregistered, for example offline. `StreamVideo.reset(disconnect: true)` returns the same result, but clears `StreamVideo.instance` even when the disconnect fails, so a retry needs a reference to the client taken before the reset. Disconnecting first avoids that:

  ```dart
  Future<bool> logOut() async {
    if (!StreamVideo.isInitialized()) return true;
    final client = StreamVideo.instance;

    // Leaves the calls and unregisters the push device.
    final result = await client.disconnect();
    if (result.isFailure) {
      // The user is disconnected, but this device can still ring for them.
      // Keep the client, and call this again to retry.
      return false;
    }

    await StreamVideo.reset();
    await client.dispose();
    return true;
  }
  ```

  Show the failure or retry it, as fits the app. `reset` and `dispose` without a successful `disconnect()` leave the device registered.

- `connect()` after `dispose()` fails. Create a new client.
- A first `connect()` that fails returns the failure at once. If the network caused it, for example because the device is offline, the client keeps trying in the background, as in 1.x, until it connects or you call `disconnect()` or `dispose()`. Do not sign the user out for such a failure. Any other failure, such as a rejected token, is not retried, where 1.x kept trying: fix the cause and call `connect()` again.
- `connect()` while the user is connected now registers the push device, unless you pass `registerPushDevice: false`. In 1.x it did nothing.
- `disconnect()` also unregisters the push device when the user never connected, and leaves the user disconnected even when unregistering fails.
- Calls to `connect()` and `disconnect()` run one at a time, in the order they were made. A `disconnect()` no longer cancels a `connect()` that is in flight.
- A request to Stream's API that gets no response fails after 10 seconds per attempt (`RetryConfig.rpcTimeout`). 1.x had no timeout.

New in 2.0: `StreamVideo.instance.ready` completes once the automatic connection attempt is over. For the full client API, see [Client and authentication](https://getstream.io/video/docs/flutter/v2/guides/client-auth/).
