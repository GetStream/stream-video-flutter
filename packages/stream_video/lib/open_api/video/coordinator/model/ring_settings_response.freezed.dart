// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ring_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RingSettingsResponse {
  /// Create a copy of RingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RingSettingsResponseCopyWith<RingSettingsResponse> get copyWith =>
      _$RingSettingsResponseCopyWithImpl<RingSettingsResponse>(
        this as RingSettingsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RingSettingsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RingSettingsResponse &&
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
    final _this = this as RingSettingsResponse;
    return Object.hash(
      runtimeType,
      _this.autoCancelTimeoutMs,
      _this.incomingCallTimeoutMs,
      _this.missedCallTimeoutMs,
    );
  }

  @override
  String toString() {
    final _this = this as RingSettingsResponse;
    return 'RingSettingsResponse(autoCancelTimeoutMs: ${_this.autoCancelTimeoutMs}, incomingCallTimeoutMs: ${_this.incomingCallTimeoutMs}, missedCallTimeoutMs: ${_this.missedCallTimeoutMs})';
  }
}

/// @nodoc
abstract mixin class $RingSettingsResponseCopyWith<$Res> {
  factory $RingSettingsResponseCopyWith(
    RingSettingsResponse value,
    $Res Function(RingSettingsResponse) _then,
  ) = _$RingSettingsResponseCopyWithImpl;
  @useResult
  $Res call({
    int autoCancelTimeoutMs,
    int incomingCallTimeoutMs,
    int missedCallTimeoutMs,
  });
}

/// @nodoc
class _$RingSettingsResponseCopyWithImpl<$Res>
    implements $RingSettingsResponseCopyWith<$Res> {
  _$RingSettingsResponseCopyWithImpl(this._self, this._then);

  final RingSettingsResponse _self;
  final $Res Function(RingSettingsResponse) _then;

  /// Create a copy of RingSettingsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? autoCancelTimeoutMs = null,
    Object? incomingCallTimeoutMs = null,
    Object? missedCallTimeoutMs = null,
  }) {
    return _then(
      RingSettingsResponse(
        autoCancelTimeoutMs: null == autoCancelTimeoutMs
            ? _self.autoCancelTimeoutMs
            : autoCancelTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
        incomingCallTimeoutMs: null == incomingCallTimeoutMs
            ? _self.incomingCallTimeoutMs
            : incomingCallTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
        missedCallTimeoutMs: null == missedCallTimeoutMs
            ? _self.missedCallTimeoutMs
            : missedCallTimeoutMs // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
