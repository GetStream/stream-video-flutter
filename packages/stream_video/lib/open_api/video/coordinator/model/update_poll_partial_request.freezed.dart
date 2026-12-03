// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_poll_partial_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdatePollPartialRequest {
  /// Create a copy of UpdatePollPartialRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePollPartialRequestCopyWith<UpdatePollPartialRequest> get copyWith =>
      _$UpdatePollPartialRequestCopyWithImpl<UpdatePollPartialRequest>(
        this as UpdatePollPartialRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UpdatePollPartialRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePollPartialRequest &&
            const DeepCollectionEquality().equals(other.set, _this.set) &&
            const DeepCollectionEquality().equals(other.unset, _this.unset));
  }

  @override
  int get hashCode {
    final _this = this as UpdatePollPartialRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.set),
      const DeepCollectionEquality().hash(_this.unset),
    );
  }

  @override
  String toString() {
    final _this = this as UpdatePollPartialRequest;
    return 'UpdatePollPartialRequest(set: ${_this.set}, unset: ${_this.unset})';
  }
}

/// @nodoc
abstract mixin class $UpdatePollPartialRequestCopyWith<$Res> {
  factory $UpdatePollPartialRequestCopyWith(
    UpdatePollPartialRequest value,
    $Res Function(UpdatePollPartialRequest) _then,
  ) = _$UpdatePollPartialRequestCopyWithImpl;
  @useResult
  $Res call({Map<String, Object?>? set, List<String>? unset});
}

/// @nodoc
class _$UpdatePollPartialRequestCopyWithImpl<$Res>
    implements $UpdatePollPartialRequestCopyWith<$Res> {
  _$UpdatePollPartialRequestCopyWithImpl(this._self, this._then);

  final UpdatePollPartialRequest _self;
  final $Res Function(UpdatePollPartialRequest) _then;

  /// Create a copy of UpdatePollPartialRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? set = freezed, Object? unset = freezed}) {
    return _then(
      UpdatePollPartialRequest(
        set: freezed == set
            ? _self.set
            : set // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        unset: freezed == unset
            ? _self.unset
            : unset // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
