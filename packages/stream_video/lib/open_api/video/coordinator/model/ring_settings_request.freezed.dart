// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ring_settings_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RingSettingsRequest {
  /// Create a copy of RingSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RingSettingsRequestCopyWith<RingSettingsRequest> get copyWith =>
      _$RingSettingsRequestCopyWithImpl<RingSettingsRequest>(
        this as RingSettingsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RingSettingsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RingSettingsRequest &&
            (identical(other.autoCancelTimeoutMs, _this.autoCancelTimeoutMs) ||
                other.autoCancelTimeoutMs == _this.autoCancelTimeoutMs) &&
            (identical(
                  other.incomingCallTimeoutMs,
                  _this.incomingCallTimeoutMs,
                ) ||
                other.incomingCallTimeoutMs == _this.incomingCallTimeoutMs) &&
            (identical(other.missedCallTimeoutMs, _this.missedCallTimeoutMs) ||
                other.missedCallTimeoutMs == _this.missedCallTimeoutMs));
  }

  @override
  int get hashCode {
    final _this = this as RingSettingsRequest;
    return Object.hash(
      runtimeType,
      _this.autoCancelTimeoutMs,
      _this.incomingCallTimeoutMs,
      _this.missedCallTimeoutMs,
    );
  }

  @override
  String toString() {
    final _this = this as RingSettingsRequest;
    return 'RingSettingsRequest(autoCancelTimeoutMs: ${_this.autoCancelTimeoutMs}, incomingCallTimeoutMs: ${_this.incomingCallTimeoutMs}, missedCallTimeoutMs: ${_this.missedCallTimeoutMs})';
  }
}

/// @nodoc
abstract mixin class $RingSettingsRequestCopyWith<$Res> {
  factory $RingSettingsRequestCopyWith(
    RingSettingsRequest value,
    $Res Function(RingSettingsRequest) _then,
  ) = _$RingSettingsRequestCopyWithImpl;
  @useResult
  $Res call({
    int autoCancelTimeoutMs,
    int incomingCallTimeoutMs,
    int? missedCallTimeoutMs,
  });
}

/// @nodoc
class _$RingSettingsRequestCopyWithImpl<$Res>
    implements $RingSettingsRequestCopyWith<$Res> {
  _$RingSettingsRequestCopyWithImpl(this._self, this._then);

  final RingSettingsRequest _self;
  final $Res Function(RingSettingsRequest) _then;

  /// Create a copy of RingSettingsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoCancelTimeoutMs = null,
    Object? incomingCallTimeoutMs = null,
    Object? missedCallTimeoutMs = freezed,
  }) {
    return _then(
      RingSettingsRequest(
        autoCancelTimeoutMs: null == autoCancelTimeoutMs
            ? _self.autoCancelTimeoutMs
            : autoCancelTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
        incomingCallTimeoutMs: null == incomingCallTimeoutMs
            ? _self.incomingCallTimeoutMs
            : incomingCallTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
        missedCallTimeoutMs: freezed == missedCallTimeoutMs
            ? _self.missedCallTimeoutMs
            : missedCallTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
