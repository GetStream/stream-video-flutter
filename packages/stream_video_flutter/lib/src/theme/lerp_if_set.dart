import 'package:meta/meta.dart';

/// Runs [lerp] unless both sides leave a theme property unset, so a lerped
/// theme keeps the slots neither side set.
@internal
T? lerpIfSet<T>(Object? a, Object? b, T? Function() lerp) =>
    a == null && b == null ? null : lerp();
