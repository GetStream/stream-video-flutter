import 'dart:ui';

import 'package:characters/characters.dart';
import 'package:flutter/foundation.dart';

/// What the web video picture-in-picture window shows while the participant
/// it is for has no video on: their initials in a circle, with their name
/// below.
@internal
@immutable
class VideoWindowPlaceholder {
  const VideoWindowPlaceholder({
    required this.name,
    required this.background,
    required this.avatarBackground,
    required this.avatarForeground,
    required this.textColor,
  });

  final String name;
  final Color background;
  final Color avatarBackground;
  final Color avatarForeground;
  final Color textColor;

  /// Up to two initials from [name].
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w.characters.first).join().toUpperCase();
  }

  @override
  bool operator ==(Object other) =>
      other is VideoWindowPlaceholder &&
      other.name == name &&
      other.background == background &&
      other.avatarBackground == avatarBackground &&
      other.avatarForeground == avatarForeground &&
      other.textColor == textColor;

  @override
  int get hashCode => Object.hash(
    name,
    background,
    avatarBackground,
    avatarForeground,
    textColor,
  );
}
