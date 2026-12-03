// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'enriched_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EnrichedActivity {
  /// Create a copy of EnrichedActivity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EnrichedActivityCopyWith<EnrichedActivity> get copyWith =>
      _$EnrichedActivityCopyWithImpl<EnrichedActivity>(
        this as EnrichedActivity,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as EnrichedActivity;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EnrichedActivity &&
            (identical(other.actor, _this.actor) ||
                other.actor == _this.actor) &&
            (identical(other.foreignId, _this.foreignId) ||
                other.foreignId == _this.foreignId) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            const DeepCollectionEquality().equals(
              other.latestReactions,
              _this.latestReactions,
            ) &&
            (identical(other.object, _this.object) ||
                other.object == _this.object) &&
            (identical(other.origin, _this.origin) ||
                other.origin == _this.origin) &&
            const DeepCollectionEquality().equals(
              other.ownReactions,
              _this.ownReactions,
            ) &&
            const DeepCollectionEquality().equals(
              other.reactionCounts,
              _this.reactionCounts,
            ) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score) &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.time, _this.time) || other.time == _this.time) &&
            const DeepCollectionEquality().equals(other.to, _this.to) &&
            (identical(other.verb, _this.verb) || other.verb == _this.verb));
  }

  @override
  int get hashCode {
    final _this = this as EnrichedActivity;
    return Object.hash(
      runtimeType,
      _this.actor,
      _this.foreignId,
      _this.id,
      const DeepCollectionEquality().hash(_this.latestReactions),
      _this.object,
      _this.origin,
      const DeepCollectionEquality().hash(_this.ownReactions),
      const DeepCollectionEquality().hash(_this.reactionCounts),
      _this.score,
      _this.target,
      _this.time,
      const DeepCollectionEquality().hash(_this.to),
      _this.verb,
    );
  }

  @override
  String toString() {
    final _this = this as EnrichedActivity;
    return 'EnrichedActivity(actor: ${_this.actor}, foreignId: ${_this.foreignId}, id: ${_this.id}, latestReactions: ${_this.latestReactions}, object: ${_this.object}, origin: ${_this.origin}, ownReactions: ${_this.ownReactions}, reactionCounts: ${_this.reactionCounts}, score: ${_this.score}, target: ${_this.target}, time: ${_this.time}, to: ${_this.to}, verb: ${_this.verb})';
  }
}

/// @nodoc
abstract mixin class $EnrichedActivityCopyWith<$Res> {
  factory $EnrichedActivityCopyWith(
    EnrichedActivity value,
    $Res Function(EnrichedActivity) _then,
  ) = _$EnrichedActivityCopyWithImpl;
  @useResult
  $Res call({
    Data? actor,
    String? foreignId,
    String? id,
    Map<String, List<EnrichedReaction>>? latestReactions,
    Data? object,
    Data? origin,
    Map<String, List<EnrichedReaction>>? ownReactions,
    Map<String, int>? reactionCounts,
    double? score,
    Data? target,
    String? time,
    List<String>? to,
    String? verb,
  });
}

/// @nodoc
class _$EnrichedActivityCopyWithImpl<$Res>
    implements $EnrichedActivityCopyWith<$Res> {
  _$EnrichedActivityCopyWithImpl(this._self, this._then);

  final EnrichedActivity _self;
  final $Res Function(EnrichedActivity) _then;

  /// Create a copy of EnrichedActivity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? actor = freezed,
    Object? foreignId = freezed,
    Object? id = freezed,
    Object? latestReactions = freezed,
    Object? object = freezed,
    Object? origin = freezed,
    Object? ownReactions = freezed,
    Object? reactionCounts = freezed,
    Object? score = freezed,
    Object? target = freezed,
    Object? time = freezed,
    Object? to = freezed,
    Object? verb = freezed,
  }) {
    return _then(
      EnrichedActivity(
        actor: freezed == actor
            ? _self.actor
            : actor // ignore: cast_nullable_to_non_nullable
                  as Data?,
        foreignId: freezed == foreignId
            ? _self.foreignId
            : foreignId // ignore: cast_nullable_to_non_nullable
                  as String?,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        latestReactions: freezed == latestReactions
            ? _self.latestReactions
            : latestReactions // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<EnrichedReaction>>?,
        object: freezed == object
            ? _self.object
            : object // ignore: cast_nullable_to_non_nullable
                  as Data?,
        origin: freezed == origin
            ? _self.origin
            : origin // ignore: cast_nullable_to_non_nullable
                  as Data?,
        ownReactions: freezed == ownReactions
            ? _self.ownReactions
            : ownReactions // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<EnrichedReaction>>?,
        reactionCounts: freezed == reactionCounts
            ? _self.reactionCounts
            : reactionCounts // ignore: cast_nullable_to_non_nullable
                  as Map<String, int>?,
        score: freezed == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double?,
        target: freezed == target
            ? _self.target
            : target // ignore: cast_nullable_to_non_nullable
                  as Data?,
        time: freezed == time
            ? _self.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        to: freezed == to
            ? _self.to
            : to // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        verb: freezed == verb
            ? _self.verb
            : verb // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
