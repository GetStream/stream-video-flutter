// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'query_call_participants_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueryCallParticipantsRequest {
  /// Create a copy of QueryCallParticipantsRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $QueryCallParticipantsRequestCopyWith<QueryCallParticipantsRequest>
  get copyWith =>
      _$QueryCallParticipantsRequestCopyWithImpl<QueryCallParticipantsRequest>(
        this as QueryCallParticipantsRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as QueryCallParticipantsRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueryCallParticipantsRequest &&
            const DeepCollectionEquality().equals(
              other.filterConditions,
              _this.filterConditions,
            ));
  }

  @override
  int get hashCode {
    final _this = this as QueryCallParticipantsRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.filterConditions),
    );
  }

  @override
  String toString() {
    final _this = this as QueryCallParticipantsRequest;
    return 'QueryCallParticipantsRequest(filterConditions: ${_this.filterConditions})';
  }
}

/// @nodoc
abstract mixin class $QueryCallParticipantsRequestCopyWith<$Res> {
  factory $QueryCallParticipantsRequestCopyWith(
    QueryCallParticipantsRequest value,
    $Res Function(QueryCallParticipantsRequest) _then,
  ) = _$QueryCallParticipantsRequestCopyWithImpl;
  @useResult
  $Res call({Map<String, Object?>? filterConditions});
}

/// @nodoc
class _$QueryCallParticipantsRequestCopyWithImpl<$Res>
    implements $QueryCallParticipantsRequestCopyWith<$Res> {
  _$QueryCallParticipantsRequestCopyWithImpl(this._self, this._then);

  final QueryCallParticipantsRequest _self;
  final $Res Function(QueryCallParticipantsRequest) _then;

  /// Create a copy of QueryCallParticipantsRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? filterConditions = freezed}) {
    return _then(
      QueryCallParticipantsRequest(
        filterConditions: freezed == filterConditions
            ? _self.filterConditions
            : filterConditions // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
      ),
    );
  }
}
