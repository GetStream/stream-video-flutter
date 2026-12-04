// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collect_user_feedback_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CollectUserFeedbackRequest {
  /// Create a copy of CollectUserFeedbackRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CollectUserFeedbackRequestCopyWith<CollectUserFeedbackRequest>
  get copyWith =>
      _$CollectUserFeedbackRequestCopyWithImpl<CollectUserFeedbackRequest>(
        this as CollectUserFeedbackRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CollectUserFeedbackRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CollectUserFeedbackRequest &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.rating, _this.rating) ||
                other.rating == _this.rating) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.sdk, _this.sdk) || other.sdk == _this.sdk) &&
            (identical(other.sdkVersion, _this.sdkVersion) ||
                other.sdkVersion == _this.sdkVersion) &&
            (identical(other.userSessionId, _this.userSessionId) ||
                other.userSessionId == _this.userSessionId));
  }

  @override
  int get hashCode {
    final _this = this as CollectUserFeedbackRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      _this.rating,
      _this.reason,
      _this.sdk,
      _this.sdkVersion,
      _this.userSessionId,
    );
  }

  @override
  String toString() {
    final _this = this as CollectUserFeedbackRequest;
    return 'CollectUserFeedbackRequest(custom: ${_this.custom}, rating: ${_this.rating}, reason: ${_this.reason}, sdk: ${_this.sdk}, sdkVersion: ${_this.sdkVersion}, userSessionId: ${_this.userSessionId})';
  }
}

/// @nodoc
abstract mixin class $CollectUserFeedbackRequestCopyWith<$Res> {
  factory $CollectUserFeedbackRequestCopyWith(
    CollectUserFeedbackRequest value,
    $Res Function(CollectUserFeedbackRequest) _then,
  ) = _$CollectUserFeedbackRequestCopyWithImpl;
  @useResult
  $Res call({
    Map<String, Object?>? custom,
    int rating,
    String? reason,
    String sdk,
    String sdkVersion,
    String? userSessionId,
  });
}

/// @nodoc
class _$CollectUserFeedbackRequestCopyWithImpl<$Res>
    implements $CollectUserFeedbackRequestCopyWith<$Res> {
  _$CollectUserFeedbackRequestCopyWithImpl(this._self, this._then);

  final CollectUserFeedbackRequest _self;
  final $Res Function(CollectUserFeedbackRequest) _then;

  /// Create a copy of CollectUserFeedbackRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? custom = freezed,
    Object? rating = null,
    Object? reason = freezed,
    Object? sdk = null,
    Object? sdkVersion = null,
    Object? userSessionId = freezed,
  }) {
    return _then(
      CollectUserFeedbackRequest(
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        rating: null == rating
            ? _self.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as int,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        sdk: null == sdk
            ? _self.sdk
            : sdk // ignore: cast_nullable_to_non_nullable
                  as String,
        sdkVersion: null == sdkVersion
            ? _self.sdkVersion
            : sdkVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        userSessionId: freezed == userSessionId
            ? _self.userSessionId
            : userSessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
