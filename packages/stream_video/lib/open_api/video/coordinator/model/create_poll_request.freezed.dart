// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_poll_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreatePollRequest {
  /// Create a copy of CreatePollRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CreatePollRequestCopyWith<CreatePollRequest> get copyWith =>
      _$CreatePollRequestCopyWithImpl<CreatePollRequest>(
        this as CreatePollRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as CreatePollRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CreatePollRequest &&
            (identical(other.allowAnswers, _this.allowAnswers) ||
                other.allowAnswers == _this.allowAnswers) &&
            (identical(
                  other.allowUserSuggestedOptions,
                  _this.allowUserSuggestedOptions,
                ) ||
                other.allowUserSuggestedOptions ==
                    _this.allowUserSuggestedOptions) &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.enforceUniqueVote, _this.enforceUniqueVote) ||
                other.enforceUniqueVote == _this.enforceUniqueVote) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.isClosed, _this.isClosed) ||
                other.isClosed == _this.isClosed) &&
            (identical(other.maxVotesAllowed, _this.maxVotesAllowed) ||
                other.maxVotesAllowed == _this.maxVotesAllowed) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.options,
              _this.options,
            ) &&
            (identical(other.team, _this.team) || other.team == _this.team) &&
            (identical(other.votingVisibility, _this.votingVisibility) ||
                other.votingVisibility == _this.votingVisibility));
  }

  @override
  int get hashCode {
    final _this = this as CreatePollRequest;
    return Object.hash(
      runtimeType,
      _this.allowAnswers,
      _this.allowUserSuggestedOptions,
      const DeepCollectionEquality().hash(_this.custom),
      _this.description,
      _this.enforceUniqueVote,
      _this.id,
      _this.isClosed,
      _this.maxVotesAllowed,
      _this.name,
      const DeepCollectionEquality().hash(_this.options),
      _this.team,
      _this.votingVisibility,
    );
  }

  @override
  String toString() {
    final _this = this as CreatePollRequest;
    return 'CreatePollRequest(allowAnswers: ${_this.allowAnswers}, allowUserSuggestedOptions: ${_this.allowUserSuggestedOptions}, custom: ${_this.custom}, description: ${_this.description}, enforceUniqueVote: ${_this.enforceUniqueVote}, id: ${_this.id}, isClosed: ${_this.isClosed}, maxVotesAllowed: ${_this.maxVotesAllowed}, name: ${_this.name}, options: ${_this.options}, team: ${_this.team}, votingVisibility: ${_this.votingVisibility})';
  }
}

/// @nodoc
abstract mixin class $CreatePollRequestCopyWith<$Res> {
  factory $CreatePollRequestCopyWith(
    CreatePollRequest value,
    $Res Function(CreatePollRequest) _then,
  ) = _$CreatePollRequestCopyWithImpl;
  @useResult
  $Res call({
    bool? allowAnswers,
    bool? allowUserSuggestedOptions,
    Map<String, Object?>? custom,
    String? description,
    bool? enforceUniqueVote,
    String? id,
    bool? isClosed,
    int? maxVotesAllowed,
    String name,
    List<PollOptionInput>? options,
    String? team,
    VotingVisibility? votingVisibility,
  });
}

/// @nodoc
class _$CreatePollRequestCopyWithImpl<$Res>
    implements $CreatePollRequestCopyWith<$Res> {
  _$CreatePollRequestCopyWithImpl(this._self, this._then);

  final CreatePollRequest _self;
  final $Res Function(CreatePollRequest) _then;

  /// Create a copy of CreatePollRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? allowAnswers = freezed,
    Object? allowUserSuggestedOptions = freezed,
    Object? custom = freezed,
    Object? description = freezed,
    Object? enforceUniqueVote = freezed,
    Object? id = freezed,
    Object? isClosed = freezed,
    Object? maxVotesAllowed = freezed,
    Object? name = null,
    Object? options = freezed,
    Object? team = freezed,
    Object? votingVisibility = freezed,
  }) {
    return _then(
      CreatePollRequest(
        allowAnswers: freezed == allowAnswers
            ? _self.allowAnswers
            : allowAnswers // ignore: cast_nullable_to_non_nullable
                  as bool?,
        allowUserSuggestedOptions: freezed == allowUserSuggestedOptions
            ? _self.allowUserSuggestedOptions
            : allowUserSuggestedOptions // ignore: cast_nullable_to_non_nullable
                  as bool?,
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        enforceUniqueVote: freezed == enforceUniqueVote
            ? _self.enforceUniqueVote
            : enforceUniqueVote // ignore: cast_nullable_to_non_nullable
                  as bool?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        isClosed: freezed == isClosed
            ? _self.isClosed
            : isClosed // ignore: cast_nullable_to_non_nullable
                  as bool?,
        maxVotesAllowed: freezed == maxVotesAllowed
            ? _self.maxVotesAllowed
            : maxVotesAllowed // ignore: cast_nullable_to_non_nullable
                  as int?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        options: freezed == options
            ? _self.options
            : options // ignore: cast_nullable_to_non_nullable
                  as List<PollOptionInput>?,
        team: freezed == team
            ? _self.team
            : team // ignore: cast_nullable_to_non_nullable
                  as String?,
        votingVisibility: freezed == votingVisibility
            ? _self.votingVisibility
            : votingVisibility // ignore: cast_nullable_to_non_nullable
                  as VotingVisibility?,
      ),
    );
  }
}
