import 'package:flutter_dogfooding/utils/ring_members.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ringMemberIds', () {
    test('splits the ids on commas and trims them', () {
      expect(
        ringMemberIds(' alice, bob ,carol', currentUserId: 'me'),
        ['alice', 'bob', 'carol'],
      );
    });

    test("drops the caller's own id, which rings nobody", () {
      expect(ringMemberIds('me', currentUserId: 'me'), isEmpty);
      expect(ringMemberIds('alice, me', currentUserId: 'me'), ['alice']);
    });

    test('drops blank ids, which the backend refuses', () {
      expect(ringMemberIds('', currentUserId: 'me'), isEmpty);
      expect(ringMemberIds(' , alice,, ', currentUserId: 'me'), ['alice']);
    });

    test('rings each user once, in the order given', () {
      expect(
        ringMemberIds('bob, alice, bob', currentUserId: 'me'),
        ['bob', 'alice'],
      );
    });
  });
}
