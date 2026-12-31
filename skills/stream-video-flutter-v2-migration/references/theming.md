# Theming

Part of the 1.x to 2.0 migration notes for the Stream Video Flutter SDK. "Behaviour changes" lists hold changes that compile without an error or warning.

The UI components are built on the Stream design system and take their colors, typography, spacing and icons from a new theme extension, `StreamTheme`. `StreamVideoTheme` still exists and holds one theme per video component.

Register both on your `ThemeData`, for the dark theme too (`StreamTheme.dark()` and `StreamVideoTheme.dark()`), and move your brand colors and fonts to `StreamTheme`:

```dart
MaterialApp(
  theme: ThemeData(
    brightness: Brightness.light,
    extensions: [
      StreamTheme(
        brightness: Brightness.light,
        colorScheme: StreamColorScheme.light(
          brand: StreamColorSwatch.fromColor(Colors.teal),
        ),
      ),
      StreamVideoTheme.light(),
    ],
  ),
  home: home,
);
```

Both extensions are optional. Without a `StreamTheme`, the components build a default one from the brightness and font of your `ThemeData`.

> **Warning.** `StreamVideoTheme.colorTheme` and `textTheme` still compile, without a deprecation warning, but almost no component reads them any more. A 1.x app that set its colors and text styles there loses them after the upgrade. Move the values to `StreamTheme`.

Component themes on `StreamVideoTheme`:

| 1.x field                                     | In 2.0                                                                                                                                                                              |
| --------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `callParticipantTheme`                        | Deprecated and nullable. Use `participantTileTheme`, `participantLabelTheme`, `connectionQualityIndicatorTheme` and `callParticipantsGridTheme`.                                   |
| `localVideoTheme`                             | Deprecated and not read. Use `floatingParticipantTileTheme`, or `StreamFloatingParticipantTileTheme` for a subtree: `localVideoWidth` and `localVideoHeight` become `style.size`, and `localVideoPadding` becomes `style.padding`. The self-view only floats in the `auto` and `speakerOneToOne` layouts, so it has no effect in `grid`. |
| `incomingCallTheme`, `outgoingCallTheme`      | Deprecated and not read. Use `incomingCallContentTheme` and `outgoingCallContentTheme`.                                                                                            |
| `lobbyViewTheme`                              | Same name, new shape: it takes one `style`, a `StreamLobbyViewStyle`. The 1.x properties no longer compile.                                                                         |
| `userAvatarTheme`                             | Only `constraints`, rounded up to an avatar size of the design system, and `initialsBackground` are applied, and the color of `initialsTextStyle` when `initialsBackground` is set. Style avatars through `avatarTheme` on `StreamTheme`.                                                                      |
| `callControlsTheme`                           | The bar's own properties still apply. The `option*` properties only reach the deprecated `CallControlOption`. Style the buttons through `buttonTheme` on `StreamTheme`.              |
| `callContentTheme.callContentBackgroundColor` | Nullable. The default is the design system's app background instead of a fixed dark color. Set it to keep a fixed color.                                                             |
| `livestreamTheme`                             | Only the three `hostsGrid*` properties are read. The rest is deprecated: use `liveIndicatorTheme`, `spectatorsIndicatorTheme`, `callDurationBadgeTheme` and `livestreamTileTheme`. |

- A `callParticipantTheme` passed to the `StreamVideoTheme(...)` constructor is still applied, apart from the three properties listed under Participants and layouts, so its colors and sizes carry over into the new tile layout. Properties you leave out get their 1.x defaults, not the new design. Set through `copyWith` or the `StreamCallParticipantTheme` widget, it has no effect.
- Member access on `callParticipantTheme` needs a null check.
- `StreamCallParticipantThemeData.copyWith` takes `showSpeakerBorder`, `speakerBorderThickness` and `speakerBorderColor` instead of the `dominantSpeaker*` names. `dart fix` renames them.
- Every icon comes from the design system through `context.streamIcons`. The package's own `StreamIcons` font is removed.

**Behaviour changes**

- The default look changed throughout: tiles, call controls, app bar, lobby, ringing screens and livestream screens follow the design system. Compare your screens after the upgrade.
- The call controls and the floating self-view take their shadow color from `shadowColor` on the `StreamColorScheme` of `StreamTheme`. `ThemeData.shadowColor` no longer affects them.
- A `callControlsTheme` passed to the `StreamVideoTheme(...)` constructor or through `merge` was dropped silently by 1.x, and now applies.

For the new theme, see [Video theme](https://getstream.io/video/docs/flutter/v2/video-theme/).

### Localization

The lobby, the ringing screens, the control tooltips and the other texts of the UI are now localized. In 1.x most of them were always in English.

A class that extends `StreamVideoFlutterLocalizations` directly has to implement about 150 new members. Extend a shipped language, such as `StreamVideoFlutterLocalizationsEn` from `package:stream_video_flutter/stream_video_flutter_l10n.dart`, and override what you need.

**Behaviour changes**

- The SDK ships English and Dutch. An app that registers Dutch, or its own translation, now shows these texts in that language.

See [Localization](https://getstream.io/video/docs/flutter/v2/guides/localization/).
