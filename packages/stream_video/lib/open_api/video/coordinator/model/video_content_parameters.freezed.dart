// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'video_content_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VideoContentParameters {
  /// Create a copy of VideoContentParameters
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $VideoContentParametersCopyWith<VideoContentParameters> get copyWith =>
      _$VideoContentParametersCopyWithImpl<VideoContentParameters>(
        this as VideoContentParameters,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as VideoContentParameters;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VideoContentParameters &&
            const DeepCollectionEquality().equals(
              other.harmLabels,
              _this.harmLabels,
            ) &&
            (identical(other.labelOperator, _this.labelOperator) ||
                other.labelOperator == _this.labelOperator));
  }

  @override
  int get hashCode {
    final _this = this as VideoContentParameters;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.harmLabels),
      _this.labelOperator,
    );
  }

  @override
  String toString() {
    final _this = this as VideoContentParameters;
    return 'VideoContentParameters(harmLabels: ${_this.harmLabels}, labelOperator: ${_this.labelOperator})';
  }
}

/// @nodoc
abstract mixin class $VideoContentParametersCopyWith<$Res> {
  factory $VideoContentParametersCopyWith(
    VideoContentParameters value,
    $Res Function(VideoContentParameters) _then,
  ) = _$VideoContentParametersCopyWithImpl;
  @useResult
  $Res call({List<String>? harmLabels, String? labelOperator});
}

/// @nodoc
class _$VideoContentParametersCopyWithImpl<$Res>
    implements $VideoContentParametersCopyWith<$Res> {
  _$VideoContentParametersCopyWithImpl(this._self, this._then);

  final VideoContentParameters _self;
  final $Res Function(VideoContentParameters) _then;

  /// Create a copy of VideoContentParameters
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? harmLabels = freezed, Object? labelOperator = freezed}) {
    return _then(
      VideoContentParameters(
        harmLabels: freezed == harmLabels
            ? _self.harmLabels
            : harmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        labelOperator: freezed == labelOperator
            ? _self.labelOperator
            : labelOperator // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
