// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'filter_config_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FilterConfigResponse {
  /// Create a copy of FilterConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FilterConfigResponseCopyWith<FilterConfigResponse> get copyWith =>
      _$FilterConfigResponseCopyWithImpl<FilterConfigResponse>(
        this as FilterConfigResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FilterConfigResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FilterConfigResponse &&
            const DeepCollectionEquality().equals(
              other.aiImageLabels,
              _this.aiImageLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.aiImageOcrLabels,
              _this.aiImageOcrLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.aiImageTaxonomy,
              _this.aiImageTaxonomy,
            ) &&
            const DeepCollectionEquality().equals(
              other.aiTextLabels,
              _this.aiTextLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.configKeys,
              _this.configKeys,
            ) &&
            const DeepCollectionEquality().equals(
              other.filterableCustomKeys,
              _this.filterableCustomKeys,
            ) &&
            const DeepCollectionEquality().equals(
              other.llmLabels,
              _this.llmLabels,
            ) &&
            const DeepCollectionEquality().equals(
              other.ruleNames,
              _this.ruleNames,
            ));
  }

  @override
  int get hashCode {
    final _this = this as FilterConfigResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.aiImageLabels),
      const DeepCollectionEquality().hash(_this.aiImageOcrLabels),
      const DeepCollectionEquality().hash(_this.aiImageTaxonomy),
      const DeepCollectionEquality().hash(_this.aiTextLabels),
      const DeepCollectionEquality().hash(_this.configKeys),
      const DeepCollectionEquality().hash(_this.filterableCustomKeys),
      const DeepCollectionEquality().hash(_this.llmLabels),
      const DeepCollectionEquality().hash(_this.ruleNames),
    );
  }

  @override
  String toString() {
    final _this = this as FilterConfigResponse;
    return 'FilterConfigResponse(aiImageLabels: ${_this.aiImageLabels}, aiImageOcrLabels: ${_this.aiImageOcrLabels}, aiImageTaxonomy: ${_this.aiImageTaxonomy}, aiTextLabels: ${_this.aiTextLabels}, configKeys: ${_this.configKeys}, filterableCustomKeys: ${_this.filterableCustomKeys}, llmLabels: ${_this.llmLabels}, ruleNames: ${_this.ruleNames})';
  }
}

/// @nodoc
abstract mixin class $FilterConfigResponseCopyWith<$Res> {
  factory $FilterConfigResponseCopyWith(
    FilterConfigResponse value,
    $Res Function(FilterConfigResponse) _then,
  ) = _$FilterConfigResponseCopyWithImpl;
  @useResult
  $Res call({
    List<String>? aiImageLabels,
    List<String>? aiImageOcrLabels,
    Map<String, List<String>>? aiImageTaxonomy,
    List<String>? aiTextLabels,
    List<String>? configKeys,
    List<String>? filterableCustomKeys,
    List<String> llmLabels,
    List<String>? ruleNames,
  });
}

/// @nodoc
class _$FilterConfigResponseCopyWithImpl<$Res>
    implements $FilterConfigResponseCopyWith<$Res> {
  _$FilterConfigResponseCopyWithImpl(this._self, this._then);

  final FilterConfigResponse _self;
  final $Res Function(FilterConfigResponse) _then;

  /// Create a copy of FilterConfigResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? aiImageLabels = freezed,
    Object? aiImageOcrLabels = freezed,
    Object? aiImageTaxonomy = freezed,
    Object? aiTextLabels = freezed,
    Object? configKeys = freezed,
    Object? filterableCustomKeys = freezed,
    Object? llmLabels = null,
    Object? ruleNames = freezed,
  }) {
    return _then(
      FilterConfigResponse(
        aiImageLabels: freezed == aiImageLabels
            ? _self.aiImageLabels
            : aiImageLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        aiImageOcrLabels: freezed == aiImageOcrLabels
            ? _self.aiImageOcrLabels
            : aiImageOcrLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        aiImageTaxonomy: freezed == aiImageTaxonomy
            ? _self.aiImageTaxonomy
            : aiImageTaxonomy // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>?,
        aiTextLabels: freezed == aiTextLabels
            ? _self.aiTextLabels
            : aiTextLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        configKeys: freezed == configKeys
            ? _self.configKeys
            : configKeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        filterableCustomKeys: freezed == filterableCustomKeys
            ? _self.filterableCustomKeys
            : filterableCustomKeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        llmLabels: null == llmLabels
            ? _self.llmLabels
            : llmLabels // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        ruleNames: freezed == ruleNames
            ? _self.ruleNames
            : ruleNames // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
