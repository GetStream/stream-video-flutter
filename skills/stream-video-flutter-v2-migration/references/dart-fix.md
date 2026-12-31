# Run dart fix

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

Run `dart fix` once on your last 1.x version, and again after upgrading. Repeat the second one until it proposes nothing new: some fixes apply only after a rename.

### Limit it to the SDK

A plain `dart fix --apply` fixes every lint the app has, in every file, and can add packages to `pubspec.yaml`. Always name the codes and one file:

```bash
python3 <skill-dir>/scripts/scan.py <app-root> --files
dart fix --dry-run --code=deprecated_member_use,undefined_named_parameter,undefined_class,undefined_getter,undefined_method,undefined_identifier <file>
```

1. `--files` lists the Dart files that can use the SDK. Do the dry run for each of them, from the app root. `dart fix` takes one file at a time.
2. Tell the user which files would change, and ask before applying.
3. Read each file, then run the same command with `--apply` instead of `--dry-run`.
4. Compare the file with what you read. `deprecated_member_use` also covers deprecations from Flutter and other packages, for example `withOpacity`, which becomes `withValues`. Put back every change that is not a Stream Video API. The dry run keeps proposing those: ignore them.

`dart fix` only migrates a file that imports a Stream package directly. In a file that gets the SDK through a file of the app that exports it, it proposes nothing: make the same changes there by hand, from the analyzer's messages.

### Restore the Material and Cupertino imports

> This section holds while the SDK is built on `package:flutter/material.dart`. Check the `pubspec.yaml` of the installed `stream_video_flutter` in the pub cache first, before and again after the upgrade. If it depends on `material_ui`, the SDK's themes need the `material_ui` types: do not restore the imports, and tell the user that the app has to move to `material_ui`.

On Flutter 3.47 and later, `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated, and `dart fix --apply` also applies Flutter's own migration: the imports become `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`, and, when it runs without `--code`, `pubspec.yaml` can gain `material_ui: any` and `cupertino_ui: any`. The SDK's themes and widgets are built on `package:flutter/material.dart`, so an app that moves stops compiling, for example with `The element type 'StreamTheme' can't be assigned to the list type 'ThemeExtension<dynamic>'`. `--code=` cannot leave this out: it shares the code `deprecated_member_use` with the SDK's fixes.

1. Before the first apply, search the app for `package:material_ui/`, `package:cupertino_ui/` and the two pubspec entries. If the app already used them, stop and tell the user: its theme cannot hold the SDK's themes.
2. After each apply, change the imports it rewrote back to `package:flutter/material.dart` and `package:flutter/cupertino.dart`, keeping any `as`, `show` or `hide`.
3. If `pubspec.yaml` gained `material_ui` or `cupertino_ui`, remove those lines, and run `flutter pub get`.
4. Only then run the analyzer. Its deprecation messages about the two imports are expected.

### What it migrates

The first run matters because 2.0 removes methods that were deprecated in 1.x, together with their fixes: `observeCoreCallKitEvents`, `observeCallAcceptCallKitEvent`, `observeCallDeclinedCallKitEvent`, `observeCallEndedCallKitEvent` and `onCallKitEvent`. `handleVoipPushNotification` is removed too and never had a fix: rename it to `handleRingingFlowNotifications` by hand.

After upgrading, `dart fix` migrates:

| Area              | What is migrated                                                                                                                                                                                                                                              |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Users             | `User.regular(userId:, extraData:)` to `User(id:, custom:)`. The old constructor is a compile error until the fix runs |
| Errors and events | `VideoError` to `StreamVideoException`, every `CoordinatorCall*Event` and `CoordinatorIngress*Event` to `StreamCall*Event`, `user` to `acceptedBy` and `rejectedBy` on the accepted and rejected events, `CallKitEvent` to `RingingEvent`                                                 |
| Calls             | `DisconnectReason.callEnded()` to `nativeCallEnded()`, `NoiseCancellationSettingsMode` to `FeatureActivationMode`                                                                                                                                           |
| Call controls     | The ten control renames (see Call controls), the removed color parameters, `initialLayout` to `layout`                                                                                                                                    |
| Livestream        | `LivestreamSpeakerphoneOption` to `StreamLivestreamMuteButton`, with its two icon themes |
| Participants      | `ParticipantLayoutMode.spotlight` to `speakerTop` and `pictureInPicture` to `speakerOneToOne`, `enableLocalVideo` to `enableFloatingSelfView`, `localVideoParticipantBuilder` to `floatingSelfViewBuilder`, parameters that `StreamCallParticipant` ignores |
| Push              | The iOS push configuration options that no longer have an effect                                                                                                                                                                                              |

It does not migrate the following. Each is described in the reference for its area:

- `UserToken.jwt`, `UserType.authenticated`, and the 1.x arguments of `User(info:)`, `User.guest` and `User.anonymous`.
- `Result.fold`, `Result.error` and `failure.error`.
- `asStream()` and `valueOrNull`, which are removed, and `call.state.valueStream`, which still compiles with a deprecation warning. Delete `.valueStream` by hand.
- The audio members of `RtcMediaDeviceNotifier.instance`, which moved to `PlatformAudioController.instance`.
- The ringing methods on `StreamVideo`, which moved to `StreamVideo.ringing`. The old ones still compile, with a deprecation warning.
- The `livestreamEndedBuilder`, `livestreamBackstageBuilder` and `livestreamControlsBuilder` of `LivestreamPlayer`, and the `callState` argument of `LivestreamContent`.
- The builders of `StreamCallContainer`, whose second parameter is now `props`.
- The `call.connectOptions` setter, `ifInvisibleBy`, and wrapping a comparator in `CallParticipantSort`.
- Code that constructs events, and anything in Swift or Kotlin.
