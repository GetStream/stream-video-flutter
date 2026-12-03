// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_display_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MediaDisplayResponse {
  /// Create a copy of MediaDisplayResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MediaDisplayResponseCopyWith<MediaDisplayResponse> get copyWith =>
      _$MediaDisplayResponseCopyWithImpl<MediaDisplayResponse>(
        this as MediaDisplayResponse,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as MediaDisplayResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MediaDisplayResponse &&
            (identical(other.auditReveal, _this.auditReveal) ||
                other.auditReveal == _this.auditReveal) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.revealRestricted, _this.revealRestricted) ||
                other.revealRestricted == _this.revealRestricted));
  }

  @override
  int get hashCode {
    final _this = this as MediaDisplayResponse;
    return Object.hash(
      runtimeType,
      _this.auditReveal,
      _this.mode,
      _this.revealRestricted,
    );
  }

  @override
  String toString() {
    final _this = this as MediaDisplayResponse;
    return 'MediaDisplayResponse(auditReveal: ${_this.auditReveal}, mode: ${_this.mode}, revealRestricted: ${_this.revealRestricted})';
  }
}

/// @nodoc
abstract mixin class $MediaDisplayResponseCopyWith<$Res> {
  factory $MediaDisplayResponseCopyWith(
    MediaDisplayResponse value,
    $Res Function(MediaDisplayResponse) _then,
  ) = _$MediaDisplayResponseCopyWithImpl;
  @useResult
  $Res call({
    bool auditReveal,
    MediaDisplayResponseMode mode,
    bool revealRestricted,
  });
}

/// @nodoc
class _$MediaDisplayResponseCopyWithImpl<$Res>
    implements $MediaDisplayResponseCopyWith<$Res> {
  _$MediaDisplayResponseCopyWithImpl(this._self, this._then);

  final MediaDisplayResponse _self;
  final $Res Function(MediaDisplayResponse) _then;

  /// Create a copy of MediaDisplayResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? auditReveal = null,
    Object? mode = null,
    Object? revealRestricted = null,
  }) {
    return _then(
      MediaDisplayResponse(
        auditReveal: null == auditReveal
            ? _self.auditReveal
            : auditReveal // ignore: cast_nullable_to_non_nullable
                  as bool,
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as MediaDisplayResponseMode,
        revealRestricted: null == revealRestricted
            ? _self.revealRestricted
            : revealRestricted // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
