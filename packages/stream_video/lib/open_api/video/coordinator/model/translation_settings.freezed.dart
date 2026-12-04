// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'translation_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranslationSettings {
  /// Create a copy of TranslationSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TranslationSettingsCopyWith<TranslationSettings> get copyWith =>
      _$TranslationSettingsCopyWithImpl<TranslationSettings>(
        this as TranslationSettings,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as TranslationSettings;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TranslationSettings &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ));
  }

  @override
  int get hashCode {
    final _this = this as TranslationSettings;
    return Object.hash(
      runtimeType,
      _this.enabled,
      const DeepCollectionEquality().hash(_this.languages),
    );
  }

  @override
  String toString() {
    final _this = this as TranslationSettings;
    return 'TranslationSettings(enabled: ${_this.enabled}, languages: ${_this.languages})';
  }
}

/// @nodoc
abstract mixin class $TranslationSettingsCopyWith<$Res> {
  factory $TranslationSettingsCopyWith(
    TranslationSettings value,
    $Res Function(TranslationSettings) _then,
  ) = _$TranslationSettingsCopyWithImpl;
  @useResult
  $Res call({bool? enabled, List<TranslationSettingsLanguages>? languages});
}

/// @nodoc
class _$TranslationSettingsCopyWithImpl<$Res>
    implements $TranslationSettingsCopyWith<$Res> {
  _$TranslationSettingsCopyWithImpl(this._self, this._then);

  final TranslationSettings _self;
  final $Res Function(TranslationSettings) _then;

  /// Create a copy of TranslationSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? enabled = freezed, Object? languages = freezed}) {
    return _then(
      TranslationSettings(
        enabled: freezed == enabled
            ? _self.enabled
            : enabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        languages: freezed == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<TranslationSettingsLanguages>?,
      ),
    );
  }
}
