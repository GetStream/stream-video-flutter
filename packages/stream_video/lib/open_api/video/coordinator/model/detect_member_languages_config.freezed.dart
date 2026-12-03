// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'detect_member_languages_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DetectMemberLanguagesConfig {
  /// Create a copy of DetectMemberLanguagesConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DetectMemberLanguagesConfigCopyWith<DetectMemberLanguagesConfig>
  get copyWith =>
      _$DetectMemberLanguagesConfigCopyWithImpl<DetectMemberLanguagesConfig>(
        this as DetectMemberLanguagesConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as DetectMemberLanguagesConfig;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DetectMemberLanguagesConfig &&
            (identical(other.maxLanguages, _this.maxLanguages) ||
                other.maxLanguages == _this.maxLanguages) &&
            (identical(other.minMemberShare, _this.minMemberShare) ||
                other.minMemberShare == _this.minMemberShare));
  }

  @override
  int get hashCode {
    final _this = this as DetectMemberLanguagesConfig;
    return Object.hash(runtimeType, _this.maxLanguages, _this.minMemberShare);
  }

  @override
  String toString() {
    final _this = this as DetectMemberLanguagesConfig;
    return 'DetectMemberLanguagesConfig(maxLanguages: ${_this.maxLanguages}, minMemberShare: ${_this.minMemberShare})';
  }
}

/// @nodoc
abstract mixin class $DetectMemberLanguagesConfigCopyWith<$Res> {
  factory $DetectMemberLanguagesConfigCopyWith(
    DetectMemberLanguagesConfig value,
    $Res Function(DetectMemberLanguagesConfig) _then,
  ) = _$DetectMemberLanguagesConfigCopyWithImpl;
  @useResult
  $Res call({int? maxLanguages, int? minMemberShare});
}

/// @nodoc
class _$DetectMemberLanguagesConfigCopyWithImpl<$Res>
    implements $DetectMemberLanguagesConfigCopyWith<$Res> {
  _$DetectMemberLanguagesConfigCopyWithImpl(this._self, this._then);

  final DetectMemberLanguagesConfig _self;
  final $Res Function(DetectMemberLanguagesConfig) _then;

  /// Create a copy of DetectMemberLanguagesConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? maxLanguages = freezed,
    Object? minMemberShare = freezed,
  }) {
    return _then(
      DetectMemberLanguagesConfig(
        maxLanguages: freezed == maxLanguages
            ? _self.maxLanguages
            : maxLanguages // ignore: cast_nullable_to_non_nullable
                  as int?,
        minMemberShare: freezed == minMemberShare
            ? _self.minMemberShare
            : minMemberShare // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}
