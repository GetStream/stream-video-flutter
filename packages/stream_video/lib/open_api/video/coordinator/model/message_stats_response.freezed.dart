// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_stats_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MessageStatsResponse {
  /// Create a copy of MessageStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MessageStatsResponseCopyWith<MessageStatsResponse> get copyWith =>
      _$MessageStatsResponseCopyWithImpl<MessageStatsResponse>(
        this as MessageStatsResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MessageStatsResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MessageStatsResponse &&
            const DeepCollectionEquality().equals(
              other.countOverTime,
              _this.countOverTime,
            ));
  }

  @override
  int get hashCode {
    final _this = this as MessageStatsResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.countOverTime),
    );
  }

  @override
  String toString() {
    final _this = this as MessageStatsResponse;
    return 'MessageStatsResponse(countOverTime: ${_this.countOverTime})';
  }
}

/// @nodoc
abstract mixin class $MessageStatsResponseCopyWith<$Res> {
  factory $MessageStatsResponseCopyWith(
    MessageStatsResponse value,
    $Res Function(MessageStatsResponse) _then,
  ) = _$MessageStatsResponseCopyWithImpl;
  @useResult
  $Res call({List<CountByMinuteResponse>? countOverTime});
}

/// @nodoc
class _$MessageStatsResponseCopyWithImpl<$Res>
    implements $MessageStatsResponseCopyWith<$Res> {
  _$MessageStatsResponseCopyWithImpl(this._self, this._then);

  final MessageStatsResponse _self;
  final $Res Function(MessageStatsResponse) _then;

  /// Create a copy of MessageStatsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? countOverTime = freezed}) {
    return _then(
      MessageStatsResponse(
        countOverTime: freezed == countOverTime
            ? _self.countOverTime
            : countOverTime // ignore: cast_nullable_to_non_nullable
                  as List<CountByMinuteResponse>?,
      ),
    );
  }
}
