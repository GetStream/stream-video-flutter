// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reaction_group_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReactionGroupResponse {
  /// Create a copy of ReactionGroupResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReactionGroupResponseCopyWith<ReactionGroupResponse> get copyWith =>
      _$ReactionGroupResponseCopyWithImpl<ReactionGroupResponse>(
        this as ReactionGroupResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ReactionGroupResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReactionGroupResponse &&
            (identical(other.count, _this.count) ||
                other.count == _this.count) &&
            (identical(other.firstReactionAt, _this.firstReactionAt) ||
                other.firstReactionAt == _this.firstReactionAt) &&
            (identical(other.lastReactionAt, _this.lastReactionAt) ||
                other.lastReactionAt == _this.lastReactionAt) &&
            const DeepCollectionEquality().equals(
              other.latestReactionsBy,
              _this.latestReactionsBy,
            ) &&
            (identical(other.sumScores, _this.sumScores) ||
                other.sumScores == _this.sumScores));
  }

  @override
  int get hashCode {
    final _this = this as ReactionGroupResponse;
    return Object.hash(
      runtimeType,
      _this.count,
      _this.firstReactionAt,
      _this.lastReactionAt,
      const DeepCollectionEquality().hash(_this.latestReactionsBy),
      _this.sumScores,
    );
  }

  @override
  String toString() {
    final _this = this as ReactionGroupResponse;
    return 'ReactionGroupResponse(count: ${_this.count}, firstReactionAt: ${_this.firstReactionAt}, lastReactionAt: ${_this.lastReactionAt}, latestReactionsBy: ${_this.latestReactionsBy}, sumScores: ${_this.sumScores})';
  }
}

/// @nodoc
abstract mixin class $ReactionGroupResponseCopyWith<$Res> {
  factory $ReactionGroupResponseCopyWith(
    ReactionGroupResponse value,
    $Res Function(ReactionGroupResponse) _then,
  ) = _$ReactionGroupResponseCopyWithImpl;
  @useResult
  $Res call({
    int count,
    DateTime firstReactionAt,
    DateTime lastReactionAt,
    List<ReactionGroupUserResponse> latestReactionsBy,
    int sumScores,
  });
}

/// @nodoc
class _$ReactionGroupResponseCopyWithImpl<$Res>
    implements $ReactionGroupResponseCopyWith<$Res> {
  _$ReactionGroupResponseCopyWithImpl(this._self, this._then);

  final ReactionGroupResponse _self;
  final $Res Function(ReactionGroupResponse) _then;

  /// Create a copy of ReactionGroupResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? count = null,
    Object? firstReactionAt = null,
    Object? lastReactionAt = null,
    Object? latestReactionsBy = null,
    Object? sumScores = null,
  }) {
    return _then(
      ReactionGroupResponse(
        count: null == count
            ? _self.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
        firstReactionAt: null == firstReactionAt
            ? _self.firstReactionAt
            : firstReactionAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastReactionAt: null == lastReactionAt
            ? _self.lastReactionAt
            : lastReactionAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        latestReactionsBy: null == latestReactionsBy
            ? _self.latestReactionsBy
            : latestReactionsBy // ignore: cast_nullable_to_non_nullable
                  as List<ReactionGroupUserResponse>,
        sumScores: null == sumScores
            ? _self.sumScores
            : sumScores // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
