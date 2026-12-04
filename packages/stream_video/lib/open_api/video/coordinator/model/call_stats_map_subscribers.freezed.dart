// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_stats_map_subscribers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallStatsMapSubscribers {
  /// Create a copy of CallStatsMapSubscribers
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallStatsMapSubscribersCopyWith<CallStatsMapSubscribers> get copyWith =>
      _$CallStatsMapSubscribersCopyWithImpl<CallStatsMapSubscribers>(
        this as CallStatsMapSubscribers,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallStatsMapSubscribers;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallStatsMapSubscribers &&
            const DeepCollectionEquality().equals(
              other.locations,
              _this.locations,
            ) &&
            const DeepCollectionEquality().equals(
              other.participants,
              _this.participants,
            ));
  }

  @override
  int get hashCode {
    final _this = this as CallStatsMapSubscribers;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.locations),
      const DeepCollectionEquality().hash(_this.participants),
    );
  }

  @override
  String toString() {
    final _this = this as CallStatsMapSubscribers;
    return 'CallStatsMapSubscribers(locations: ${_this.locations}, participants: ${_this.participants})';
  }
}

/// @nodoc
abstract mixin class $CallStatsMapSubscribersCopyWith<$Res> {
  factory $CallStatsMapSubscribersCopyWith(
    CallStatsMapSubscribers value,
    $Res Function(CallStatsMapSubscribers) _then,
  ) = _$CallStatsMapSubscribersCopyWithImpl;
  @useResult
  $Res call({
    List<CallStatsMapLocation> locations,
    List<CallStatsMapSubscriber>? participants,
  });
}

/// @nodoc
class _$CallStatsMapSubscribersCopyWithImpl<$Res>
    implements $CallStatsMapSubscribersCopyWith<$Res> {
  _$CallStatsMapSubscribersCopyWithImpl(this._self, this._then);

  final CallStatsMapSubscribers _self;
  final $Res Function(CallStatsMapSubscribers) _then;

  /// Create a copy of CallStatsMapSubscribers
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? locations = null, Object? participants = freezed}) {
    return _then(
      CallStatsMapSubscribers(
        locations: null == locations
            ? _self.locations
            : locations // ignore: cast_nullable_to_non_nullable
                  as List<CallStatsMapLocation>,
        participants: freezed == participants
            ? _self.participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<CallStatsMapSubscriber>?,
      ),
    );
  }
}
