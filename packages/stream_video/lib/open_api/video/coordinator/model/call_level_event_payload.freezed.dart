// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'call_level_event_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CallLevelEventPayload {
  /// Create a copy of CallLevelEventPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CallLevelEventPayloadCopyWith<CallLevelEventPayload> get copyWith =>
      _$CallLevelEventPayloadCopyWithImpl<CallLevelEventPayload>(
        this as CallLevelEventPayload,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CallLevelEventPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CallLevelEventPayload &&
            (identical(other.eventType, _this.eventType) ||
                other.eventType == _this.eventType) &&
            const DeepCollectionEquality().equals(
              other.payload,
              _this.payload,
            ) &&
            (identical(other.timestamp, _this.timestamp) ||
                other.timestamp == _this.timestamp) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as CallLevelEventPayload;
    return Object.hash(
      runtimeType,
      _this.eventType,
      const DeepCollectionEquality().hash(_this.payload),
      _this.timestamp,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as CallLevelEventPayload;
    return 'CallLevelEventPayload(eventType: ${_this.eventType}, payload: ${_this.payload}, timestamp: ${_this.timestamp}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $CallLevelEventPayloadCopyWith<$Res> {
  factory $CallLevelEventPayloadCopyWith(
    CallLevelEventPayload value,
    $Res Function(CallLevelEventPayload) _then,
  ) = _$CallLevelEventPayloadCopyWithImpl;
  @useResult
  $Res call({
    String eventType,
    Map<String, Object?>? payload,
    int timestamp,
    String userId,
  });
}

/// @nodoc
class _$CallLevelEventPayloadCopyWithImpl<$Res>
    implements $CallLevelEventPayloadCopyWith<$Res> {
  _$CallLevelEventPayloadCopyWithImpl(this._self, this._then);

  final CallLevelEventPayload _self;
  final $Res Function(CallLevelEventPayload) _then;

  /// Create a copy of CallLevelEventPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? eventType = null,
    Object? payload = freezed,
    Object? timestamp = null,
    Object? userId = null,
  }) {
    return _then(
      CallLevelEventPayload(
        eventType: null == eventType
            ? _self.eventType
            : eventType // ignore: cast_nullable_to_non_nullable
                  as String,
        payload: freezed == payload
            ? _self.payload
            : payload // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        timestamp: null == timestamp
            ? _self.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as int,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
