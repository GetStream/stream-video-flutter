// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poll_option_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PollOptionRequest {
  /// Create a copy of PollOptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PollOptionRequestCopyWith<PollOptionRequest> get copyWith =>
      _$PollOptionRequestCopyWithImpl<PollOptionRequest>(
        this as PollOptionRequest,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PollOptionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PollOptionRequest &&
            const DeepCollectionEquality().equals(other.custom, _this.custom) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.text, _this.text) || other.text == _this.text));
  }

  @override
  int get hashCode {
    final _this = this as PollOptionRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.custom),
      _this.id,
      _this.text,
    );
  }

  @override
  String toString() {
    final _this = this as PollOptionRequest;
    return 'PollOptionRequest(custom: ${_this.custom}, id: ${_this.id}, text: ${_this.text})';
  }
}

/// @nodoc
abstract mixin class $PollOptionRequestCopyWith<$Res> {
  factory $PollOptionRequestCopyWith(
    PollOptionRequest value,
    $Res Function(PollOptionRequest) _then,
  ) = _$PollOptionRequestCopyWithImpl;
  @useResult
  $Res call({Map<String, Object?>? custom, String id, String? text});
}

/// @nodoc
class _$PollOptionRequestCopyWithImpl<$Res>
    implements $PollOptionRequestCopyWith<$Res> {
  _$PollOptionRequestCopyWithImpl(this._self, this._then);

  final PollOptionRequest _self;
  final $Res Function(PollOptionRequest) _then;

  /// Create a copy of PollOptionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? custom = freezed,
    Object? id = null,
    Object? text = freezed,
  }) {
    return _then(
      PollOptionRequest(
        custom: freezed == custom
            ? _self.custom
            : custom // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>?,
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        text: freezed == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
