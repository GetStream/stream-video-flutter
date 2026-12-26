import 'package:flutter_test/flutter_test.dart';
import 'package:stream_video/src/models/call_credentials.dart';
import 'package:stream_video/src/token/token.dart';
import 'package:stream_video/src/utils/result.dart';

void main() {
  // {"alg":"HS256","typ":"JWT"}.{"user_id":"jane"}.signature
  const jwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiamFuZSJ9.c2lnbmF0dXJl';

  test('a user token does not print its value', () {
    final token = UserToken.jwt(jwt);

    expect('$token', contains('jane'));
    expect('$token', isNot(contains(jwt)));
    expect('${Result.success(token)}', isNot(contains(jwt)));
    expect(token.rawValue, jwt);
  });

  test('call credentials print neither the SFU token nor the password', () {
    const credentials = CallCredentials(
      sfuServer: CallSfuServer(name: 'sfu', url: 'url', wsEndpoint: 'ws'),
      sfuToken: 'sfu-secret',
      iceServers: [
        CallIceServer(
          username: 'user',
          password: 'turn-secret',
          urls: ['turn:example.invalid'],
        ),
      ],
    );

    expect('$credentials', isNot(contains('-secret')));
  });
}
