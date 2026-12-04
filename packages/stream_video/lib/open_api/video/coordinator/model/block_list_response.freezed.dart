// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'block_list_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BlockListResponse {
  /// Create a copy of BlockListResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BlockListResponseCopyWith<BlockListResponse> get copyWith =>
      _$BlockListResponseCopyWithImpl<BlockListResponse>(
        this as BlockListResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BlockListResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BlockListResponse &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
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
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.ownerUserId, _this.ownerUserId) ||
                other.ownerUserId == _this.ownerUserId) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            const DeepCollectionEquality().equals(other.words, _this.words));
  }

  @override
  int get hashCode {
    final _this = this as BlockListResponse;
    return Object.hash(
      runtimeType,
      _this.createdAt,
      _this.id,
      _this.isConfusableFoldingEnabled,
      _this.isLeetCheckEnabled,
      _this.isPluralCheckEnabled,
      _this.isSubstringMatchingEnabled,
      _this.name,
      _this.ownerUserId,
      _this.team,
      _this.type,
      _this.updatedAt,
      const DeepCollectionEquality().hash(_this.words),
    );
  }

  @override
  String toString() {
    final _this = this as BlockListResponse;
    return 'BlockListResponse(createdAt: ${_this.createdAt}, id: ${_this.id}, isConfusableFoldingEnabled: ${_this.isConfusableFoldingEnabled}, isLeetCheckEnabled: ${_this.isLeetCheckEnabled}, isPluralCheckEnabled: ${_this.isPluralCheckEnabled}, isSubstringMatchingEnabled: ${_this.isSubstringMatchingEnabled}, name: ${_this.name}, ownerUserId: ${_this.ownerUserId}, team: ${_this.team}, type: ${_this.type}, updatedAt: ${_this.updatedAt}, words: ${_this.words})';
  }
}

/// @nodoc
abstract mixin class $BlockListResponseCopyWith<$Res> {
  factory $BlockListResponseCopyWith(
    BlockListResponse value,
    $Res Function(BlockListResponse) _then,
  ) = _$BlockListResponseCopyWithImpl;
  @useResult
  $Res call({
    DateTime? createdAt,
    String? id,
    bool isConfusableFoldingEnabled,
    bool isLeetCheckEnabled,
    bool isPluralCheckEnabled,
    bool isSubstringMatchingEnabled,
    String name,
    String? ownerUserId,
    String? team,
    String type,
    DateTime? updatedAt,
    List<String> words,
  });
}

/// @nodoc
class _$BlockListResponseCopyWithImpl<$Res>
    implements $BlockListResponseCopyWith<$Res> {
  _$BlockListResponseCopyWithImpl(this._self, this._then);

  final BlockListResponse _self;
  final $Res Function(BlockListResponse) _then;

  /// Create a copy of BlockListResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? createdAt = freezed,
    Object? id = freezed,
    Object? isConfusableFoldingEnabled = null,
    Object? isLeetCheckEnabled = null,
    Object? isPluralCheckEnabled = null,
    Object? isSubstringMatchingEnabled = null,
    Object? name = null,
    Object? ownerUserId = freezed,
    Object? team = freezed,
    Object? type = null,
    Object? updatedAt = freezed,
    Object? words = null,
  }) {
    return _then(
      BlockListResponse(
        createdAt: freezed == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        isConfusableFoldingEnabled: null == isConfusableFoldingEnabled
            ? _self.isConfusableFoldingEnabled
            : isConfusableFoldingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        isLeetCheckEnabled: null == isLeetCheckEnabled
            ? _self.isLeetCheckEnabled
            : isLeetCheckEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        isPluralCheckEnabled: null == isPluralCheckEnabled
            ? _self.isPluralCheckEnabled
            : isPluralCheckEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        isSubstringMatchingEnabled: null == isSubstringMatchingEnabled
            ? _self.isSubstringMatchingEnabled
            : isSubstringMatchingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        ownerUserId: freezed == ownerUserId
            ? _self.ownerUserId
            : ownerUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: freezed == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        words: null == words
            ? _self.words
            : words // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}
