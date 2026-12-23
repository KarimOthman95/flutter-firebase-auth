import 'package:flutter_application_1/features/auth/domain/validation/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators', () {
    test(
      'validateDisplayName accepts 2..40 trimmed chars and rejects others',
      () {
        expect(AuthValidators.validateDisplayName('  Ali  '), isNull);
        expect(AuthValidators.validateDisplayName('A'), isNotNull);
        expect(AuthValidators.validateDisplayName('A' * 41), isNotNull);
      },
    );

    test('validateEmail trims, checks format, and rejects invalid emails', () {
      expect(AuthValidators.validateEmail('  User@Example.COM '), isNull);
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
    });

    test('validatePassword requires at least 8 characters', () {
      expect(AuthValidators.validatePassword('12345678'), isNull);
      expect(AuthValidators.validatePassword('1234567'), isNotNull);
    });

    test('validateConfirmPassword checks equality', () {
      expect(
        AuthValidators.validateConfirmPassword('12345678', '12345678'),
        isNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('12345678', '87654321'),
        isNotNull,
      );
    });
  });
}
