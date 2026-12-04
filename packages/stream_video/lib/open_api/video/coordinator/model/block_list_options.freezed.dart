// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'block_list_options.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BlockListOptions {
  /// Create a copy of BlockListOptions
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BlockListOptionsCopyWith<BlockListOptions> get copyWith =>
      _$BlockListOptionsCopyWithImpl<BlockListOptions>(
        this as BlockListOptions,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as BlockListOptions;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BlockListOptions &&
            (identical(other.behavior, _this.behavior) ||
                other.behavior == _this.behavior) &&
            (identical(other.blocklist, _this.blocklist) ||
                other.blocklist == _this.blocklist));
  }

  @override
  int get hashCode {
    final _this = this as BlockListOptions;
    return Object.hash(runtimeType, _this.behavior, _this.blocklist);
  }

  @override
  String toString() {
    final _this = this as BlockListOptions;
    return 'BlockListOptions(behavior: ${_this.behavior}, blocklist: ${_this.blocklist})';
  }
}

/// @nodoc
abstract mixin class $BlockListOptionsCopyWith<$Res> {
  factory $BlockListOptionsCopyWith(
    BlockListOptions value,
    $Res Function(BlockListOptions) _then,
  ) = _$BlockListOptionsCopyWithImpl;
  @useResult
  $Res call({ChannelModerationBehavior behavior, String blocklist});
}

/// @nodoc
class _$BlockListOptionsCopyWithImpl<$Res>
    implements $BlockListOptionsCopyWith<$Res> {
  _$BlockListOptionsCopyWithImpl(this._self, this._then);

  final BlockListOptions _self;
  final $Res Function(BlockListOptions) _then;

  /// Create a copy of BlockListOptions
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? behavior = null, Object? blocklist = null}) {
    return _then(
      BlockListOptions(
        behavior: null == behavior
            ? _self.behavior
            : behavior // ignore: cast_nullable_to_non_nullable
                  as ChannelModerationBehavior,
        blocklist: null == blocklist
            ? _self.blocklist
            : blocklist // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
