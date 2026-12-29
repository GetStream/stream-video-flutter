import 'package:meta/meta.dart';
import 'package:stream_core/stream_core.dart' show User, UserType;

import 'call_metadata.dart';
import 'user_info.dart';

extension UserInfoExtension on User {
  UserInfo toUserInfo() => UserInfo(
    id: id,
    name: originalName ?? '',
    image: image,
    role: role,
    teams: teams,
    extraData: custom,
  );
}

@internal
extension UserToCallUserExtension on User {
  CallUser toCallUser() => CallUser(
    id: id,
    name: originalName ?? '',
    roles: [role],
    image: image ?? '',
    custom: custom,
    teams: teams,
  );
}

extension UserInfoToUserExtension on UserInfo {
  User toUser({UserType type = UserType.regular}) => User(
    id: id,
    name: name.isEmpty ? null : name,
    image: image,
    role: role,
    teams: teams,
    custom: extraData,
    type: type,
  );
}
