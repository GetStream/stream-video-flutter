// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hls_player_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HLSPlayerEvent {
  /// Create a copy of HLSPlayerEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HLSPlayerEventCopyWith<HLSPlayerEvent> get copyWith =>
      _$HLSPlayerEventCopyWithImpl<HLSPlayerEvent>(
        this as HLSPlayerEvent,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as HLSPlayerEvent;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HLSPlayerEvent &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.type, _this.type) || other.type == _this.type));
  }

  @override
  int get hashCode {
    final _this = this as HLSPlayerEvent;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.data),
      _this.timestamp,
      _this.type,
    );
  }

  @override
  String toString() {
    final _this = this as HLSPlayerEvent;
    return 'HLSPlayerEvent(data: ${_this.data}, timestamp: ${_this.timestamp}, type: ${_this.type})';
  }
}

/// @nodoc
abstract mixin class $HLSPlayerEventCopyWith<$Res> {
  factory $HLSPlayerEventCopyWith(
    HLSPlayerEvent value,
    $Res Function(HLSPlayerEvent) _then,
  ) = _$HLSPlayerEventCopyWithImpl;
  @useResult
  $Res call({Map<String, Object?>? data, int timestamp, String type});
}

/// @nodoc
class _$HLSPlayerEventCopyWithImpl<$Res>
    implements $HLSPlayerEventCopyWith<$Res> {
  _$HLSPlayerEventCopyWithImpl(this._self, this._then);

  final HLSPlayerEvent _self;
  final $Res Function(HLSPlayerEvent) _then;

  /// Create a copy of HLSPlayerEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? data = freezed,
    Object? timestamp = null,
    Object? type = null,
  }) {
    return _then(
      HLSPlayerEvent(
        data: freezed == data
            ? _self.data
            : data // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        timestamp: null == timestamp
            ? _self.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as int,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
