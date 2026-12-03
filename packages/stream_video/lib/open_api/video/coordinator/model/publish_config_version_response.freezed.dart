// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'publish_config_version_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PublishConfigVersionResponse {
  /// Create a copy of PublishConfigVersionResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PublishConfigVersionResponseCopyWith<PublishConfigVersionResponse>
  get copyWith =>
      _$PublishConfigVersionResponseCopyWithImpl<PublishConfigVersionResponse>(
        this as PublishConfigVersionResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PublishConfigVersionResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PublishConfigVersionResponse &&
            (identical(other.config, _this.config) ||
                other.config == _this.config) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration));
  }

  @override
  int get hashCode {
    final _this = this as PublishConfigVersionResponse;
    return Object.hash(runtimeType, _this.config, _this.duration);
  }

  @override
  String toString() {
    final _this = this as PublishConfigVersionResponse;
    return 'PublishConfigVersionResponse(config: ${_this.config}, duration: ${_this.duration})';
  }
}

/// @nodoc
abstract mixin class $PublishConfigVersionResponseCopyWith<$Res> {
  factory $PublishConfigVersionResponseCopyWith(
    PublishConfigVersionResponse value,
    $Res Function(PublishConfigVersionResponse) _then,
  ) = _$PublishConfigVersionResponseCopyWithImpl;
  @useResult
  $Res call({ConfigResponse? config, String duration});
}

/// @nodoc
class _$PublishConfigVersionResponseCopyWithImpl<$Res>
    implements $PublishConfigVersionResponseCopyWith<$Res> {
  _$PublishConfigVersionResponseCopyWithImpl(this._self, this._then);

  final PublishConfigVersionResponse _self;
  final $Res Function(PublishConfigVersionResponse) _then;

  /// Create a copy of PublishConfigVersionResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? config = freezed, Object? duration = null}) {
    return _then(
      PublishConfigVersionResponse(
        config: freezed == config
            ? _self.config
            : config // ignore: cast_nullable_to_non_nullable
                  as ConfigResponse?,
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
