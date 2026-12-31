# Results, errors and state streams

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

### `Result`

| 1.x                                                    | 2.0                                                               |
| ------------------------------------------------------ | ----------------------------------------------------------------- |
| `result.fold(success: ..., failure: ...)`              | `result.foldResult(success: ..., failure: ...)`                   |
| `Result.error('message')`                              | `failureWithError('message')`                                     |
| `Result.errorWithCause(message, cause, stackTrace)`    | `failureWithError(message, cause: cause, stackTrace: stackTrace)` |
| `failure.error.message`                                | `failure.videoError.message`                                      |
| `whenOrElse`, `whenOrNull`, `foldOrElse`, `foldOrNull` | A `switch` over the result                                        |

`fold` still exists, with other parameters: `fold(onSuccess: (data) ..., onFailure: (error, stackTrace) ...)`. `Result` is a sealed class, so a `switch` over it is exhaustive:

```dart
final result = await call.getOrCreate();

final text = switch (result) {
  Success(:final data) => 'created: ${data.wasCreated}',
  Failure(:final videoError) => videoError.message,
};
```

`when`, `map`, `getDataOrNull`, `getErrorOrNull`, `isSuccess` and `isFailure` are unchanged.

### Errors

`VideoError` is renamed to `StreamVideoException`, and `VideoErrorWithCause` to `StreamVideoExceptionWithCause`. The old names are deprecated aliases, and `dart fix` renames them.

- `error.cause is ApiException` no longer compiles: the generated `ApiException` is gone. Read the server's answer from the error itself: `apiStatusCode`, `apiErrorCode`, `isUnrecoverable`, `retryAfter` and `apiError`. `cause` is deprecated.
- `error.apiError` returns a `StreamApiError?` instead of the generated `APIError?`.

**Behaviour changes**

- `error.cause is StreamApiError` compiles but never matches. Read `error.apiError`.
- `StreamVideoException` implements `Exception`, not `Error`. An `on Error catch` clause no longer catches it.
- Error messages changed, and a failed join returns the error of its last attempt. Do not match on message text. Check the type instead, for example `CallLeftException`.

### State and event streams

`call.state`, `call.callEvents`, `call.stats` and the fields of `StreamVideo.instance.state` are now streams themselves. `call.state` and the client state fields also have a current `value`:

| 1.x                                                | 2.0                                             |
| -------------------------------------------------- | ----------------------------------------------- |
| `call.state.valueStream`, `call.state.asStream()`  | `call.state`                                    |
| `call.state.valueOrNull`                           | `call.state.value`                              |
| `call.state.hasValue`                              | Remove the check: there is always a value       |
| `call.callEvents.asStream()`                       | `call.callEvents`                               |
| `call.state.firstWhere(test, timeLimit: duration)` | `call.state.firstWhere(test).timeout(duration)` |

`valueStream` still compiles, with a deprecation warning, and returns the emitter itself. The other 1.x names in the table are removed.

`on<T>()` and `waitFor<T>(timeLimit:)` on `call.callEvents` are unchanged.

**Behaviour changes**

- A value equal to the previous one is no longer emitted. Code that used a repeated identical state as a tick stops firing.
- `StreamVideo.instance.state.incomingCall`, `activeCall`, `outgoingCall` and `appLifecycleState` start with `null`: a listener gets `null` as soon as it subscribes, and `.value` returns `null` instead of throwing. In 1.x they emitted nothing until the first call. Check a listener that closes a screen on `null`.
- `call.callEvents` carries only the events of that call. In 1.x it also delivered the events of every other call the user was involved in. Listen to `StreamVideo.instance.events` for those.

### Events

`StreamVideo.instance.events` now delivers the same `StreamCall*Event` types as `call.callEvents`. The `CoordinatorCall*Event` names are deprecated aliases, and `dart fix` renames them. `CoordinatorConnectedEvent`, `CoordinatorDisconnectedEvent`, `CoordinatorReconnectedEvent` and `CoordinatorHealthCheckEvent` keep their names.

- Reading an event or checking its type keeps compiling, apart from the `custom` maps below. Constructing a `CoordinatorCall*Event`, in a test for example, does not: `callCid` is positional, the created and ringing events take their fields directly instead of `data:`, and the accepted and rejected events have no `user:`. Code that constructs a `StreamCallRingingEvent` has to add `video:`.
- `event.data` on the created and ringing events is deprecated. Read `event.callCid` and `event.metadata`.
- A `switch` that had cases for both `CoordinatorCallEndedEvent` and `StreamCallEndedEvent` now has the same case twice. Remove one.
- The `custom` map of some events, such as the reaction and custom events, is now a `Map<String, Object?>`, so a value can be null. `call.state.value.custom` is still a `Map<String, Object>`.

**Behaviour changes**

- A check such as `event is StreamCallRingingEvent` on `StreamVideo.instance.events` now matches. In 1.x that stream only carried the `Coordinator*` types, so such a branch never ran.
