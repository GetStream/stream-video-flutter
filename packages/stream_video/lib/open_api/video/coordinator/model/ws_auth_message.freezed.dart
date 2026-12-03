// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ws_auth_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WSAuthMessage {
  /// Create a copy of WSAuthMessage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $WSAuthMessageCopyWith<WSAuthMessage> get copyWith =>
      _$WSAuthMessageCopyWithImpl<WSAuthMessage>(
        this as WSAuthMessage,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as WSAuthMessage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is WSAuthMessage &&
            (identical(other.eventProtocol, _this.eventProtocol) ||
                other.eventProtocol == _this.eventProtocol) &&
            const DeepCollectionEquality().equals(
              other.memberCustomInclude,
              _this.memberCustomInclude,
            ) &&
            const DeepCollectionEquality().equals(
              other.products,
              _this.products,
            ) &&
            (identical(other.token, _this.token) ||
                other.token == _this.token));
  }

  @override
  int get hashCode {
    final _this = this as WSAuthMessage;
    return Object.hash(
      runtimeType,
      _this.eventProtocol,
      const DeepCollectionEquality().hash(_this.memberCustomInclude),
      const DeepCollectionEquality().hash(_this.products),
      _this.token,
    );
  }

  @override
  String toString() {
    final _this = this as WSAuthMessage;
    return 'WSAuthMessage(eventProtocol: ${_this.eventProtocol}, memberCustomInclude: ${_this.memberCustomInclude}, products: ${_this.products}, token: ${_this.token})';
  }
}

/// @nodoc
abstract mixin class $WSAuthMessageCopyWith<$Res> {
  factory $WSAuthMessageCopyWith(
    WSAuthMessage value,
    $Res Function(WSAuthMessage) _then,
  ) = _$WSAuthMessageCopyWithImpl;
  @useResult
  $Res call({
    int? eventProtocol,
    List<String>? memberCustomInclude,
    List<WSAuthMessageProducts>? products,
    String token,
  });
}

/// @nodoc
class _$WSAuthMessageCopyWithImpl<$Res>
    implements $WSAuthMessageCopyWith<$Res> {
  _$WSAuthMessageCopyWithImpl(this._self, this._then);

  final WSAuthMessage _self;
  final $Res Function(WSAuthMessage) _then;

  /// Create a copy of WSAuthMessage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? eventProtocol = freezed,
    Object? memberCustomInclude = freezed,
    Object? products = freezed,
    Object? token = null,
  }) {
    return _then(
      WSAuthMessage(
        eventProtocol: freezed == eventProtocol
            ? _self.eventProtocol
            : eventProtocol // ignore: cast_nullable_to_non_nullable
                  as int?,
        memberCustomInclude: freezed == memberCustomInclude
            ? _self.memberCustomInclude
            : memberCustomInclude // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        products: freezed == products
            ? _self.products
            : products // ignore: cast_nullable_to_non_nullable
                  as List<WSAuthMessageProducts>?,
        token: null == token
            ? _self.token
            : token // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}
