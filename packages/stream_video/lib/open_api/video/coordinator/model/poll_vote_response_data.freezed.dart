// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poll_vote_response_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PollVoteResponseData {
  /// Create a copy of PollVoteResponseData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PollVoteResponseDataCopyWith<PollVoteResponseData> get copyWith =>
      _$PollVoteResponseDataCopyWithImpl<PollVoteResponseData>(
        this as PollVoteResponseData,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PollVoteResponseData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PollVoteResponseData &&
            (identical(other.answerText, _this.answerText) ||
                other.answerText == _this.answerText) &&
            const DeepCollectionEquality().equals(
              other.answerTextI18n,
              _this.answerTextI18n,
            ) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.isAnswer, _this.isAnswer) ||
                other.isAnswer == _this.isAnswer) &&
            (identical(other.optionId, _this.optionId) ||
                other.optionId == _this.optionId) &&
            (identical(other.pollId, _this.pollId) ||
                other.pollId == _this.pollId) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId));
  }

  @override
  int get hashCode {
    final _this = this as PollVoteResponseData;
    return Object.hash(
      runtimeType,
      _this.answerText,
      const DeepCollectionEquality().hash(_this.answerTextI18n),
      _this.createdAt,
      _this.id,
      _this.isAnswer,
      _this.optionId,
      _this.pollId,
      _this.updatedAt,
      _this.user,
      _this.userId,
    );
  }

  @override
  String toString() {
    final _this = this as PollVoteResponseData;
    return 'PollVoteResponseData(answerText: ${_this.answerText}, answerTextI18n: ${_this.answerTextI18n}, createdAt: ${_this.createdAt}, id: ${_this.id}, isAnswer: ${_this.isAnswer}, optionId: ${_this.optionId}, pollId: ${_this.pollId}, updatedAt: ${_this.updatedAt}, user: ${_this.user}, userId: ${_this.userId})';
  }
}

/// @nodoc
abstract mixin class $PollVoteResponseDataCopyWith<$Res> {
  factory $PollVoteResponseDataCopyWith(
    PollVoteResponseData value,
    $Res Function(PollVoteResponseData) _then,
  ) = _$PollVoteResponseDataCopyWithImpl;
  @useResult
  $Res call({
    String? answerText,
    Map<String, String>? answerTextI18n,
    DateTime createdAt,
    String id,
    bool? isAnswer,
    String optionId,
    String pollId,
    DateTime updatedAt,
    UserResponse? user,
    String? userId,
  });
}

/// @nodoc
class _$PollVoteResponseDataCopyWithImpl<$Res>
    implements $PollVoteResponseDataCopyWith<$Res> {
  _$PollVoteResponseDataCopyWithImpl(this._self, this._then);

  final PollVoteResponseData _self;
  final $Res Function(PollVoteResponseData) _then;

  /// Create a copy of PollVoteResponseData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? answerText = freezed,
    Object? answerTextI18n = freezed,
    Object? createdAt = null,
    Object? id = null,
    Object? isAnswer = freezed,
    Object? optionId = null,
    Object? pollId = null,
    Object? updatedAt = null,
    Object? user = freezed,
    Object? userId = freezed,
  }) {
    return _then(
      PollVoteResponseData(
        answerText: freezed == answerText
            ? _self.answerText
            : answerText // ignore: cast_nullable_to_non_nullable
                  as String?,
        answerTextI18n: freezed == answerTextI18n
            ? _self.answerTextI18n
            : answerTextI18n // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        isAnswer: freezed == isAnswer
            ? _self.isAnswer
            : isAnswer // ignore: cast_nullable_to_non_nullable
                  as bool?,
        optionId: null == optionId
            ? _self.optionId
            : optionId // ignore: cast_nullable_to_non_nullable
                  as String,
        pollId: null == pollId
            ? _self.pollId
            : pollId // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        user: freezed == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        userId: freezed == userId
            ? _self.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
