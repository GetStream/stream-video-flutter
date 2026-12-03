// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unpin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnpinRequest {
  /// Create a copy of UnpinRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UnpinRequestCopyWith<UnpinRequest> get copyWith =>
      _$UnpinRequestCopyWithImpl<UnpinRequest>(
        this as UnpinRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UnpinRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UnpinRequest &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as UnpinRequest;
    return Object.hash(runtimeType, _this.sessionId, _this.userId);
  }

  @override
  String toString() {
    final _this = this as UnpinRequest;
    return 'UnpinRequest(sessionId: ${_this.sessionId}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $UnpinRequestCopyWith<$Res> {
  factory $UnpinRequestCopyWith(
    UnpinRequest value,
    $Res Function(UnpinRequest) _then,
  ) = _$UnpinRequestCopyWithImpl;
  @useResult
  $Res call({String sessionId, String userId});
}

/// @nodoc
class _$UnpinRequestCopyWithImpl<$Res> implements $UnpinRequestCopyWith<$Res> {
  _$UnpinRequestCopyWithImpl(this._self, this._then);

  final UnpinRequest _self;
  final $Res Function(UnpinRequest) _then;

  /// Create a copy of UnpinRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? sessionId = null, Object? userId = null}) {
    return _then(
      UnpinRequest(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
