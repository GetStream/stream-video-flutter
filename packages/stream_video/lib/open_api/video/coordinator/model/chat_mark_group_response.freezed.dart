// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_mark_group_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatMarkGroupResponse {
  /// Create a copy of ChatMarkGroupResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChatMarkGroupResponseCopyWith<ChatMarkGroupResponse> get copyWith =>
      _$ChatMarkGroupResponseCopyWithImpl<ChatMarkGroupResponse>(
        this as ChatMarkGroupResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as ChatMarkGroupResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ChatMarkGroupResponse &&
            (identical(other.count, _this.count) ||
                other.count == _this.count) &&
            const DeepCollectionEquality().equals(
              other.latestBy,
              _this.latestBy,
            ));
  }

  @override
  int get hashCode {
    final _this = this as ChatMarkGroupResponse;
    return Object.hash(
      runtimeType,
      _this.count,
      const DeepCollectionEquality().hash(_this.latestBy),
    );
  }

  @override
  String toString() {
    final _this = this as ChatMarkGroupResponse;
    return 'ChatMarkGroupResponse(count: ${_this.count}, latestBy: ${_this.latestBy})';
  }
}

/// @nodoc
abstract mixin class $ChatMarkGroupResponseCopyWith<$Res> {
  factory $ChatMarkGroupResponseCopyWith(
    ChatMarkGroupResponse value,
    $Res Function(ChatMarkGroupResponse) _then,
  ) = _$ChatMarkGroupResponseCopyWithImpl;
  @useResult
  $Res call({int count, List<ChatMessageMarkerResponse> latestBy});
}

/// @nodoc
class _$ChatMarkGroupResponseCopyWithImpl<$Res>
    implements $ChatMarkGroupResponseCopyWith<$Res> {
  _$ChatMarkGroupResponseCopyWithImpl(this._self, this._then);

  final ChatMarkGroupResponse _self;
  final $Res Function(ChatMarkGroupResponse) _then;

  /// Create a copy of ChatMarkGroupResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? count = null, Object? latestBy = null}) {
    return _then(
      ChatMarkGroupResponse(
        count: null == count
            ? _self.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
        latestBy: null == latestBy
            ? _self.latestBy
            : latestBy // ignore: cast_nullable_to_non_nullable
                  as List<ChatMessageMarkerResponse>,
      ),
    );
  }
}
