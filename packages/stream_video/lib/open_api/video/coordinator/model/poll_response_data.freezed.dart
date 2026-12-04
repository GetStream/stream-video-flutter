// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poll_response_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PollResponseData {
  /// Create a copy of PollResponseData
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PollResponseDataCopyWith<PollResponseData> get copyWith =>
      _$PollResponseDataCopyWithImpl<PollResponseData>(
        this as PollResponseData,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PollResponseData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PollResponseData &&
            (identical(other.allowAnswers, _this.allowAnswers) ||
                other.allowAnswers == _this.allowAnswers) &&
            (identical(
                  other.allowUserSuggestedOptions,
                  _this.allowUserSuggestedOptions,
                ) ||
                other.allowUserSuggestedOptions ==
                    _this.allowUserSuggestedOptions) &&
            (identical(other.answersCount, _this.answersCount) ||
                other.answersCount == _this.answersCount) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.createdBy, _this.createdBy) ||
                other.createdBy == _this.createdBy) &&
            (identical(other.createdById, _this.createdById) ||
                other.createdById == _this.createdById) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            const DeepCollectionEquality().equals(
              other.descriptionI18n,
              _this.descriptionI18n,
            ) &&
            (identical(other.enforceUniqueVote, _this.enforceUniqueVote) ||
                other.enforceUniqueVote == _this.enforceUniqueVote) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.isClosed, _this.isClosed) ||
                other.isClosed == _this.isClosed) &&
            const DeepCollectionEquality().equals(
              other.latestAnswers,
              _this.latestAnswers,
            ) &&
            const DeepCollectionEquality().equals(
              other.latestVotesByOption,
              _this.latestVotesByOption,
            ) &&
            (identical(other.maxVotesAllowed, _this.maxVotesAllowed) ||
                other.maxVotesAllowed == _this.maxVotesAllowed) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.nameI18n,
              _this.nameI18n,
            ) &&
            const DeepCollectionEquality().equals(
              other.options,
              _this.options,
            ) &&
            const DeepCollectionEquality().equals(
              other.ownVotes,
              _this.ownVotes,
            ) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.voteCount, _this.voteCount) ||
                other.voteCount == _this.voteCount) &&
            const DeepCollectionEquality().equals(
              other.voteCountsByOption,
              _this.voteCountsByOption,
            ) &&
            (identical(other.votingVisibility, _this.votingVisibility) ||
                other.votingVisibility == _this.votingVisibility));
  }

  @override
  int get hashCode {
    final _this = this as PollResponseData;
    return Object.hashAll([
      runtimeType,
      _this.allowAnswers,
      _this.allowUserSuggestedOptions,
      _this.answersCount,
      _this.createdAt,
      _this.createdBy,
      _this.createdById,
      const DeepCollectionEquality().hash(_this.custom),
      _this.description,
      const DeepCollectionEquality().hash(_this.descriptionI18n),
      _this.enforceUniqueVote,
      _this.id,
      _this.isClosed,
      const DeepCollectionEquality().hash(_this.latestAnswers),
      const DeepCollectionEquality().hash(_this.latestVotesByOption),
      _this.maxVotesAllowed,
      _this.name,
      const DeepCollectionEquality().hash(_this.nameI18n),
      const DeepCollectionEquality().hash(_this.options),
      const DeepCollectionEquality().hash(_this.ownVotes),
      _this.updatedAt,
      _this.voteCount,
      const DeepCollectionEquality().hash(_this.voteCountsByOption),
      _this.votingVisibility,
    ]);
  }

  @override
  String toString() {
    final _this = this as PollResponseData;
    return 'PollResponseData(allowAnswers: ${_this.allowAnswers}, allowUserSuggestedOptions: ${_this.allowUserSuggestedOptions}, answersCount: ${_this.answersCount}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, createdById: ${_this.createdById}, custom: ${_this.custom}, description: ${_this.description}, descriptionI18n: ${_this.descriptionI18n}, enforceUniqueVote: ${_this.enforceUniqueVote}, id: ${_this.id}, isClosed: ${_this.isClosed}, latestAnswers: ${_this.latestAnswers}, latestVotesByOption: ${_this.latestVotesByOption}, maxVotesAllowed: ${_this.maxVotesAllowed}, name: ${_this.name}, nameI18n: ${_this.nameI18n}, options: ${_this.options}, ownVotes: ${_this.ownVotes}, updatedAt: ${_this.updatedAt}, voteCount: ${_this.voteCount}, voteCountsByOption: ${_this.voteCountsByOption}, votingVisibility: ${_this.votingVisibility})';
  }
}

/// @nodoc
abstract mixin class $PollResponseDataCopyWith<$Res> {
  factory $PollResponseDataCopyWith(
    PollResponseData value,
    $Res Function(PollResponseData) _then,
  ) = _$PollResponseDataCopyWithImpl;
  @useResult
  $Res call({
    bool allowAnswers,
    bool allowUserSuggestedOptions,
    int answersCount,
    DateTime createdAt,
    UserResponse? createdBy,
    String createdById,
    Map<String, Object?> custom,
    String description,
    Map<String, String>? descriptionI18n,
    bool enforceUniqueVote,
    String id,
    bool? isClosed,
    List<PollVoteResponseData> latestAnswers,
    Map<String, List<PollVoteResponseData>> latestVotesByOption,
    int? maxVotesAllowed,
    String name,
    Map<String, String>? nameI18n,
    List<PollOptionResponseData> options,
    List<PollVoteResponseData> ownVotes,
    DateTime updatedAt,
    int voteCount,
    Map<String, int> voteCountsByOption,
    VotingVisibility votingVisibility,
  });
}

/// @nodoc
class _$PollResponseDataCopyWithImpl<$Res>
    implements $PollResponseDataCopyWith<$Res> {
  _$PollResponseDataCopyWithImpl(this._self, this._then);

  final PollResponseData _self;
  final $Res Function(PollResponseData) _then;

  /// Create a copy of PollResponseData
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allowAnswers = null,
    Object? allowUserSuggestedOptions = null,
    Object? answersCount = null,
    Object? createdAt = null,
    Object? createdBy = freezed,
    Object? createdById = null,
    Object? custom = null,
    Object? description = null,
    Object? descriptionI18n = freezed,
    Object? enforceUniqueVote = null,
    Object? id = null,
    Object? isClosed = freezed,
    Object? latestAnswers = null,
    Object? latestVotesByOption = null,
    Object? maxVotesAllowed = freezed,
    Object? name = null,
    Object? nameI18n = freezed,
    Object? options = null,
    Object? ownVotes = null,
    Object? updatedAt = null,
    Object? voteCount = null,
    Object? voteCountsByOption = null,
    Object? votingVisibility = null,
  }) {
    return _then(
      PollResponseData(
        allowAnswers: null == allowAnswers
            ? _self.allowAnswers
            : allowAnswers // ignore: cast_nullable_to_non_nullable
                  as bool,
        allowUserSuggestedOptions: null == allowUserSuggestedOptions
            ? _self.allowUserSuggestedOptions
            : allowUserSuggestedOptions // ignore: cast_nullable_to_non_nullable
                  as bool,
        answersCount: null == answersCount
            ? _self.answersCount
            : answersCount // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdBy: freezed == createdBy
            ? _self.createdBy
            : createdBy // ignore: cast_nullable_to_non_nullable
                  as UserResponse?,
        createdById: null == createdById
            ? _self.createdById
            : createdById // ignore: cast_nullable_to_non_nullable
                  as String,
        custom: null == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        descriptionI18n: freezed == descriptionI18n
            ? _self.descriptionI18n
            : descriptionI18n // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        enforceUniqueVote: null == enforceUniqueVote
            ? _self.enforceUniqueVote
            : enforceUniqueVote // ignore: cast_nullable_to_non_nullable
                  as bool,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        isClosed: freezed == isClosed
            ? _self.isClosed
            : isClosed // ignore: cast_nullable_to_non_nullable
                  as bool?,
        latestAnswers: null == latestAnswers
            ? _self.latestAnswers
            : latestAnswers // ignore: cast_nullable_to_non_nullable
                  as List<PollVoteResponseData>,
        latestVotesByOption: null == latestVotesByOption
            ? _self.latestVotesByOption
            : latestVotesByOption // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<PollVoteResponseData>>,
        maxVotesAllowed: freezed == maxVotesAllowed
            ? _self.maxVotesAllowed
            : maxVotesAllowed // ignore: cast_nullable_to_non_nullable
                  as int?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        nameI18n: freezed == nameI18n
            ? _self.nameI18n
            : nameI18n // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>?,
        options: null == options
            ? _self.options
            : options // ignore: cast_nullable_to_non_nullable
                  as List<PollOptionResponseData>,
        ownVotes: null == ownVotes
            ? _self.ownVotes
            : ownVotes // ignore: cast_nullable_to_non_nullable
                  as List<PollVoteResponseData>,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        voteCount: null == voteCount
            ? _self.voteCount
            : voteCount // ignore: cast_nullable_to_non_nullable
                  as int,
        voteCountsByOption: null == voteCountsByOption
            ? _self.voteCountsByOption
            : voteCountsByOption // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>,
        votingVisibility: null == votingVisibility
            ? _self.votingVisibility
            : votingVisibility // ignore: cast_nullable_to_non_nullable
                  as VotingVisibility,
      ),
    );
  }
}
