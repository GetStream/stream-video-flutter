// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hook_events.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HookEvents {
  /// Create a copy of HookEvents
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HookEventsCopyWith<HookEvents> get copyWith =>
      _$HookEventsCopyWithImpl<HookEvents>(this as HookEvents, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as HookEvents;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HookEvents &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            const DeepCollectionEquality().equals(
              other.products,
              _this.products,
            ));
  }

  @override
  int get hashCode {
    final _this = this as HookEvents;
    return Object.hash(
      runtimeType,
      _this.description,
      _this.name,
      const DeepCollectionEquality().hash(_this.products),
    );
  }

  @override
  String toString() {
    final _this = this as HookEvents;
    return 'HookEvents(description: ${_this.description}, name: ${_this.name}, products: ${_this.products})';
  }
}

/// @nodoc
abstract mixin class $HookEventsCopyWith<$Res> {
  factory $HookEventsCopyWith(
    HookEvents value,
    $Res Function(HookEvents) _then,
  ) = _$HookEventsCopyWithImpl;
  @useResult
  $Res call({String description, String name, List<String> products});
}

/// @nodoc
class _$HookEventsCopyWithImpl<$Res> implements $HookEventsCopyWith<$Res> {
  _$HookEventsCopyWithImpl(this._self, this._then);

  final HookEvents _self;
  final $Res Function(HookEvents) _then;

  /// Create a copy of HookEvents
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? description = null,
    Object? name = null,
    Object? products = null,
  }) {
    return _then(
      HookEvents(
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        products: null == products
            ? _self.products
            : products // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}
