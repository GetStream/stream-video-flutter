// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mark_reviewed_request_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MarkReviewedRequestPayload {
  /// Create a copy of MarkReviewedRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MarkReviewedRequestPayloadCopyWith<MarkReviewedRequestPayload>
  get copyWith =>
      _$MarkReviewedRequestPayloadCopyWithImpl<MarkReviewedRequestPayload>(
        this as MarkReviewedRequestPayload,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MarkReviewedRequestPayload;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MarkReviewedRequestPayload &&
            (identical(
                  other.contentToMarkAsReviewedLimit,
                  _this.contentToMarkAsReviewedLimit,
                ) ||
                other.contentToMarkAsReviewedLimit ==
                    _this.contentToMarkAsReviewedLimit) &&
            (identical(other.decisionReason, _this.decisionReason) ||
                other.decisionReason == _this.decisionReason) &&
            (identical(
                  other.disableMarkingContentAsReviewed,
                  _this.disableMarkingContentAsReviewed,
                ) ||
                other.disableMarkingContentAsReviewed ==
                    _this.disableMarkingContentAsReviewed) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @override
  int get hashCode {
    final _this = this as MarkReviewedRequestPayload;
    return Object.hash(
      runtimeType,
      _this.contentToMarkAsReviewedLimit,
      _this.decisionReason,
      _this.disableMarkingContentAsReviewed,
      _this.reason,
    );
  }

  @override
  String toString() {
    final _this = this as MarkReviewedRequestPayload;
    return 'MarkReviewedRequestPayload(contentToMarkAsReviewedLimit: ${_this.contentToMarkAsReviewedLimit}, decisionReason: ${_this.decisionReason}, disableMarkingContentAsReviewed: ${_this.disableMarkingContentAsReviewed}, reason: ${_this.reason})';
  }
}

/// @nodoc
abstract mixin class $MarkReviewedRequestPayloadCopyWith<$Res> {
  factory $MarkReviewedRequestPayloadCopyWith(
    MarkReviewedRequestPayload value,
    $Res Function(MarkReviewedRequestPayload) _then,
  ) = _$MarkReviewedRequestPayloadCopyWithImpl;
  @useResult
  $Res call({
    int? contentToMarkAsReviewedLimit,
    String? decisionReason,
    bool? disableMarkingContentAsReviewed,
    String? reason,
  });
}

/// @nodoc
class _$MarkReviewedRequestPayloadCopyWithImpl<$Res>
    implements $MarkReviewedRequestPayloadCopyWith<$Res> {
  _$MarkReviewedRequestPayloadCopyWithImpl(this._self, this._then);

  final MarkReviewedRequestPayload _self;
  final $Res Function(MarkReviewedRequestPayload) _then;

  /// Create a copy of MarkReviewedRequestPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? contentToMarkAsReviewedLimit = freezed,
    Object? decisionReason = freezed,
    Object? disableMarkingContentAsReviewed = freezed,
    Object? reason = freezed,
  }) {
    return _then(
      MarkReviewedRequestPayload(
        contentToMarkAsReviewedLimit: freezed == contentToMarkAsReviewedLimit
            ? _self.contentToMarkAsReviewedLimit
            : contentToMarkAsReviewedLimit // ignore: cast_nullable_to_non_nullable
                  as int?,
        decisionReason: freezed == decisionReason
            ? _self.decisionReason
            : decisionReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        disableMarkingContentAsReviewed:
            freezed == disableMarkingContentAsReviewed
            ? _self.disableMarkingContentAsReviewed
            : disableMarkingContentAsReviewed // ignore: cast_nullable_to_non_nullable
                  as bool?,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
