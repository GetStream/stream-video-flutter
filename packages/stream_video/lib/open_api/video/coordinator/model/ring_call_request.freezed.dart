// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ring_call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RingCallRequest {
  /// Create a copy of RingCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RingCallRequestCopyWith<RingCallRequest> get copyWith =>
      _$RingCallRequestCopyWithImpl<RingCallRequest>(
        this as RingCallRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RingCallRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RingCallRequest &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            const DeepCollectionEquality().equals(
              other.membersIds,
              _this.membersIds,
            ) &&
            (identical(other.video, _this.video) ||
                other.video == _this.video));
  }

  @override
  int get hashCode {
    final _this = this as RingCallRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      const DeepCollectionEquality().hash(_this.membersIds),
      _this.video,
    );
  }

  @override
  String toString() {
    final _this = this as RingCallRequest;
    return 'RingCallRequest(custom: ${_this.custom}, membersIds: ${_this.membersIds}, video: ${_this.video})';
  }
}

/// @nodoc
abstract mixin class $RingCallRequestCopyWith<$Res> {
  factory $RingCallRequestCopyWith(
    RingCallRequest value,
    $Res Function(RingCallRequest) _then,
  ) = _$RingCallRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? custom,
    List<String>? membersIds,
    bool? video,
  });
}

/// @nodoc
class _$RingCallRequestCopyWithImpl<$Res>
    implements $RingCallRequestCopyWith<$Res> {
  _$RingCallRequestCopyWithImpl(this._self, this._then);

  final RingCallRequest _self;
  final $Res Function(RingCallRequest) _then;

  /// Create a copy of RingCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? custom = freezed,
    Object? membersIds = freezed,
    Object? video = freezed,
  }) {
    return _then(
      RingCallRequest(
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        membersIds: freezed == membersIds
            ? _self.membersIds
            : membersIds // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        video: freezed == video
            ? _self.video
            : video // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}
