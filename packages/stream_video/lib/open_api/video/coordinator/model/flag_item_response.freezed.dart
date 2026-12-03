// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flag_item_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FlagItemResponse {
  /// Create a copy of FlagItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FlagItemResponseCopyWith<FlagItemResponse> get copyWith =>
      _$FlagItemResponseCopyWithImpl<FlagItemResponse>(
        this as FlagItemResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as FlagItemResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FlagItemResponse &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.itemId, _this.itemId) ||
                other.itemId == _this.itemId));
  }

  @override
  int get hashCode {
    final _this = this as FlagItemResponse;
    return Object.hash(runtimeType, _this.duration, _this.itemId);
  }

  @override
  String toString() {
    final _this = this as FlagItemResponse;
    return 'FlagItemResponse(duration: ${_this.duration}, itemId: ${_this.itemId})';
  }
}

/// @nodoc
abstract mixin class $FlagItemResponseCopyWith<$Res> {
  factory $FlagItemResponseCopyWith(
    FlagItemResponse value,
    $Res Function(FlagItemResponse) _then,
  ) = _$FlagItemResponseCopyWithImpl;
  @useResult
  $Res call({String duration, String itemId});
}

/// @nodoc
class _$FlagItemResponseCopyWithImpl<$Res>
    implements $FlagItemResponseCopyWith<$Res> {
  _$FlagItemResponseCopyWithImpl(this._self, this._then);

  final FlagItemResponse _self;
  final $Res Function(FlagItemResponse) _then;

  /// Create a copy of FlagItemResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? duration = null, Object? itemId = null}) {
    return _then(
      FlagItemResponse(
        duration: null == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as String,
        itemId: null == itemId
            ? _self.itemId
            : itemId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
