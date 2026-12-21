// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantReportResponse {
  @override
  bool operator ==(Object other) {
    final _this = this as ParticipantReportResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ParticipantReportResponse &&
            const DeepCollectionEquality().equals(
              other.byBrowser,
              _this.byBrowser,
            ) &&
            const DeepCollectionEquality().equals(
              other.byCountry,
              _this.byCountry,
            ) &&
            const DeepCollectionEquality().equals(
              other.byDevice,
              _this.byDevice,
            ) &&
            const DeepCollectionEquality().equals(
              other.byOperatingSystem,
              _this.byOperatingSystem,
            ) &&
            (identical(other.countOverTime, _this.countOverTime) ||
                other.countOverTime == _this.countOverTime) &&
            (identical(other.maxConcurrent, _this.maxConcurrent) ||
                other.maxConcurrent == _this.maxConcurrent) &&
            (identical(other.publishers, _this.publishers) ||
                other.publishers == _this.publishers) &&
            (identical(other.subscribers, _this.subscribers) ||
                other.subscribers == _this.subscribers) &&
            (identical(other.sum, _this.sum) || other.sum == _this.sum) &&
            (identical(other.unique, _this.unique) ||
                other.unique == _this.unique));
  }

  @override
  int get hashCode {
    final _this = this as ParticipantReportResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.byBrowser),
      const DeepCollectionEquality().hash(_this.byCountry),
      const DeepCollectionEquality().hash(_this.byDevice),
      const DeepCollectionEquality().hash(_this.byOperatingSystem),
      _this.countOverTime,
      _this.maxConcurrent,
      _this.publishers,
      _this.subscribers,
      _this.sum,
      _this.unique,
    );
  }

  @override
  String toString() {
    final _this = this as ParticipantReportResponse;
    return 'ParticipantReportResponse(byBrowser: ${_this.byBrowser}, byCountry: ${_this.byCountry}, byDevice: ${_this.byDevice}, byOperatingSystem: ${_this.byOperatingSystem}, countOverTime: ${_this.countOverTime}, maxConcurrent: ${_this.maxConcurrent}, publishers: ${_this.publishers}, subscribers: ${_this.subscribers}, sum: ${_this.sum}, unique: ${_this.unique})';
  }
}
