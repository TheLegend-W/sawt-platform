import 'package:flutter_test/flutter_test.dart';
import 'package:sawt/features/auth/presentation/validators.dart';

void main() {
  test('email validation', () {
    expect(isValidEmail('a@b.co'), isTrue);
    expect(isValidEmail('no-at-sign'), isFalse);
    expect(isValidEmail('a b@c.com'), isFalse);
  });

  test('username validation accepts 3 to 30 lowercase letters, digits and underscores', () {
    expect(isValidUsername('ab'), isFalse);
    expect(isValidUsername('abc'), isTrue);
    expect(isValidUsername('Wassim_01'), isTrue);
    expect(isValidUsername('bad name'), isFalse);
    expect(isValidUsername('a' * 31), isFalse);
  });

  test('password needs at least 8 characters', () {
    expect(isValidPassword('1234567'), isFalse);
    expect(isValidPassword('12345678'), isTrue);
  });
}
