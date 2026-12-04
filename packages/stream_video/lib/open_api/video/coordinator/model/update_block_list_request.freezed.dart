// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_block_list_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateBlockListRequest {
  /// Create a copy of UpdateBlockListRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateBlockListRequestCopyWith<UpdateBlockListRequest> get copyWith =>
      _$UpdateBlockListRequestCopyWithImpl<UpdateBlockListRequest>(
        this as UpdateBlockListRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as UpdateBlockListRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateBlockListRequest &&
            (identical(
                  other.isConfusableFoldingEnabled,
                  _this.isConfusableFoldingEnabled,
                ) ||
                other.isConfusableFoldingEnabled ==
                    _this.isConfusableFoldingEnabled) &&
            (identical(other.isLeetCheckEnabled, _this.isLeetCheckEnabled) ||
                other.isLeetCheckEnabled == _this.isLeetCheckEnabled) &&
            (identical(
                  other.isPluralCheckEnabled,
                  _this.isPluralCheckEnabled,
                ) ||
                other.isPluralCheckEnabled == _this.isPluralCheckEnabled) &&
            (identical(
                  other.isSubstringMatchingEnabled,
                  _this.isSubstringMatchingEnabled,
                ) ||
                other.isSubstringMatchingEnabled ==
                    _this.isSubstringMatchingEnabled) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.validate, _this.validate) ||
                other.validate == _this.validate) &&
            const DeepCollectionEquality().equals(other.words, _this.words));
  }

  @override
  int get hashCode {
    final _this = this as UpdateBlockListRequest;
    return Object.hash(
      runtimeType,
      _this.isConfusableFoldingEnabled,
      _this.isLeetCheckEnabled,
      _this.isPluralCheckEnabled,
      _this.isSubstringMatchingEnabled,
      _this.team,
      _this.validate,
      const DeepCollectionEquality().hash(_this.words),
    );
  }

  @override
  String toString() {
    final _this = this as UpdateBlockListRequest;
    return 'UpdateBlockListRequest(isConfusableFoldingEnabled: ${_this.isConfusableFoldingEnabled}, isLeetCheckEnabled: ${_this.isLeetCheckEnabled}, isPluralCheckEnabled: ${_this.isPluralCheckEnabled}, isSubstringMatchingEnabled: ${_this.isSubstringMatchingEnabled}, team: ${_this.team}, validate: ${_this.validate}, words: ${_this.words})';
  }
}

/// @nodoc
abstract mixin class $UpdateBlockListRequestCopyWith<$Res> {
  factory $UpdateBlockListRequestCopyWith(
    UpdateBlockListRequest value,
    $Res Function(UpdateBlockListRequest) _then,
  ) = _$UpdateBlockListRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? isConfusableFoldingEnabled,
    bool? isLeetCheckEnabled,
    bool? isPluralCheckEnabled,
    bool? isSubstringMatchingEnabled,
    String? team,
    bool? validate,
    List<String>? words,
  });
}

/// @nodoc
class _$UpdateBlockListRequestCopyWithImpl<$Res>
    implements $UpdateBlockListRequestCopyWith<$Res> {
  _$UpdateBlockListRequestCopyWithImpl(this._self, this._then);

  final UpdateBlockListRequest _self;
  final $Res Function(UpdateBlockListRequest) _then;

  /// Create a copy of UpdateBlockListRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isConfusableFoldingEnabled = freezed,
    Object? isLeetCheckEnabled = freezed,
    Object? isPluralCheckEnabled = freezed,
    Object? isSubstringMatchingEnabled = freezed,
    Object? team = freezed,
    Object? validate = freezed,
    Object? words = freezed,
  }) {
    return _then(
      UpdateBlockListRequest(
        isConfusableFoldingEnabled: freezed == isConfusableFoldingEnabled
            ? _self.isConfusableFoldingEnabled
            : isConfusableFoldingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isLeetCheckEnabled: freezed == isLeetCheckEnabled
            ? _self.isLeetCheckEnabled
            : isLeetCheckEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isPluralCheckEnabled: freezed == isPluralCheckEnabled
            ? _self.isPluralCheckEnabled
            : isPluralCheckEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isSubstringMatchingEnabled: freezed == isSubstringMatchingEnabled
            ? _self.isSubstringMatchingEnabled
            : isSubstringMatchingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        validate: freezed == validate
            ? _self.validate
            : validate // ignore: cast_nullable_to_non_nullable
                  as bool?,
        words: freezed == words
            ? _self.words
            : words // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}
