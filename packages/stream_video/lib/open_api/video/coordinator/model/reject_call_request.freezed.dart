// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reject_call_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RejectCallRequest {
  /// Create a copy of RejectCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RejectCallRequestCopyWith<RejectCallRequest> get copyWith =>
      _$RejectCallRequestCopyWithImpl<RejectCallRequest>(
        this as RejectCallRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RejectCallRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RejectCallRequest &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @override
  int get hashCode {
    final _this = this as RejectCallRequest;
    return Object.hash(runtimeType, _this.reason);
  }

  @override
  String toString() {
    final _this = this as RejectCallRequest;
    return 'RejectCallRequest(reason: ${_this.reason})';
  }
}

/// @nodoc
abstract mixin class $RejectCallRequestCopyWith<$Res> {
  factory $RejectCallRequestCopyWith(
    RejectCallRequest value,
    $Res Function(RejectCallRequest) _then,
  ) = _$RejectCallRequestCopyWithImpl;
  @useResult
  $Res call({String? reason});
}

/// @nodoc
class _$RejectCallRequestCopyWithImpl<$Res>
    implements $RejectCallRequestCopyWith<$Res> {
  _$RejectCallRequestCopyWithImpl(this._self, this._then);

  final RejectCallRequest _self;
  final $Res Function(RejectCallRequest) _then;

  /// Create a copy of RejectCallRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? reason = freezed}) {
    return _then(
      RejectCallRequest(
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
