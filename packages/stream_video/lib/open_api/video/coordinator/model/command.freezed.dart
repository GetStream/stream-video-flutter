// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'command.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Command {
  /// Create a copy of Command
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CommandCopyWith<Command> get copyWith =>
      _$CommandCopyWithImpl<Command>(this as Command, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Command;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Command &&
            (identical(other.args, _this.args) || other.args == _this.args) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.set, _this.set) || other.set == _this.set) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @override
  int get hashCode {
    final _this = this as Command;
    return Object.hash(
      runtimeType,
      _this.args,
      _this.createdAt,
      _this.description,
      _this.name,
      _this.set,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as Command;
    return 'Command(args: ${_this.args}, createdAt: ${_this.createdAt}, description: ${_this.description}, name: ${_this.name}, set: ${_this.set}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $CommandCopyWith<$Res> {
  factory $CommandCopyWith(Command value, $Res Function(Command) _then) =
      _$CommandCopyWithImpl;
  @useResult
  $Res call({
    String args,
    DateTime? createdAt,
    String description,
    String name,
    String set,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$CommandCopyWithImpl<$Res> implements $CommandCopyWith<$Res> {
  _$CommandCopyWithImpl(this._self, this._then);

  final Command _self;
  final $Res Function(Command) _then;

  /// Create a copy of Command
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? args = null,
    Object? createdAt = freezed,
    Object? description = null,
    Object? name = null,
    Object? set = null,
    Object? updatedAt = freezed,
  }) {
    return _then(
      Command(
        args: null == args
            ? _self.args
            : args // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: freezed == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        set: null == set
            ? _self.set
            : set // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: freezed == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}
