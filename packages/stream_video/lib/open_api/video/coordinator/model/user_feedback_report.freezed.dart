// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_feedback_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserFeedbackReport {
  /// Create a copy of UserFeedbackReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserFeedbackReportCopyWith<UserFeedbackReport> get copyWith =>
      _$UserFeedbackReportCopyWithImpl<UserFeedbackReport>(
        this as UserFeedbackReport,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UserFeedbackReport;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserFeedbackReport &&
            const DeepCollectionEquality().equals(
              other.countByRating,
              _this.countByRating,
            ) &&
            (identical(other.unreportedCount, _this.unreportedCount) ||
                other.unreportedCount == _this.unreportedCount));
  }

  @override
  int get hashCode {
    final _this = this as UserFeedbackReport;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.countByRating),
      _this.unreportedCount,
    );
  }

  @override
  String toString() {
    final _this = this as UserFeedbackReport;
    return 'UserFeedbackReport(countByRating: ${_this.countByRating}, unreportedCount: ${_this.unreportedCount})';
  }
}

/// @nodoc
abstract mixin class $UserFeedbackReportCopyWith<$Res> {
  factory $UserFeedbackReportCopyWith(
    UserFeedbackReport value,
    $Res Function(UserFeedbackReport) _then,
  ) = _$UserFeedbackReportCopyWithImpl;
  @useResult
  $Res call({Map<String, int> countByRating, int unreportedCount});
}

/// @nodoc
class _$UserFeedbackReportCopyWithImpl<$Res>
    implements $UserFeedbackReportCopyWith<$Res> {
  _$UserFeedbackReportCopyWithImpl(this._self, this._then);

  final UserFeedbackReport _self;
  final $Res Function(UserFeedbackReport) _then;

  /// Create a copy of UserFeedbackReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? countByRating = null, Object? unreportedCount = null}) {
    return _then(
      UserFeedbackReport(
        countByRating: null == countByRating
            ? _self.countByRating
            : countByRating // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        unreportedCount: null == unreportedCount
            ? _self.unreportedCount
            : unreportedCount // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
