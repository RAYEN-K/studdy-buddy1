import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators.validateDisplayName', () {
    test('returns error when null or shorter than 2 characters', () {
      expect(AuthValidators.validateDisplayName(null), isNotNull);
      expect(AuthValidators.validateDisplayName(''), isNotNull);
      expect(AuthValidators.validateDisplayName(' A '), isNotNull);
    });

    test('returns error when longer than 40 characters', () {
      final tooLong = 'a' * 41;
      expect(AuthValidators.validateDisplayName(tooLong), isNotNull);
    });

    test('returns null when trimmed length is between 2 and 40', () {
      expect(AuthValidators.validateDisplayName('Jo'), isNull);
      expect(AuthValidators.validateDisplayName('  Alice Smith  '), isNull);
      expect(AuthValidators.validateDisplayName('a' * 40), isNull);
    });
  });

  group('AuthValidators.validateEmail', () {
    test('returns error when empty or invalid email format', () {
      expect(AuthValidators.validateEmail(null), isNotNull);
      expect(AuthValidators.validateEmail('   '), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@'), isNotNull);
      expect(AuthValidators.validateEmail('user@domain'), isNotNull);
    });

    test('returns null for valid email even with surrounding spaces', () {
      expect(AuthValidators.validateEmail('  Student@University.EDU '), isNull);
    });
  });

  group('AuthValidators.validatePassword', () {
    test('returns error when null or shorter than 8 characters', () {
      expect(AuthValidators.validatePassword(null), isNotNull);
      expect(AuthValidators.validatePassword('1234567'), isNotNull);
    });

    test('returns null when 8 or more characters', () {
      expect(AuthValidators.validatePassword('12345678'), isNull);
    });
  });

  group('AuthValidators.validateConfirmPassword', () {
    test('returns error when empty or does not match password', () {
      expect(
        AuthValidators.validateConfirmPassword('', 'password123'),
        isNotNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('different', 'password123'),
        isNotNull,
      );
    });

    test('returns null when it matches password', () {
      expect(
        AuthValidators.validateConfirmPassword('password123', 'password123'),
        isNull,
      );
    });
  });

  group('AuthValidators normalization', () {
    test('normalizeEmail trims and lowercases email', () {
      expect(
        AuthValidators.normalizeEmail('  Alice.Smith@Example.COM  '),
        'alice.smith@example.com',
      );
    });

    test('normalizeDisplayName trims display name', () {
      expect(AuthValidators.normalizeDisplayName('  Alice  '), 'Alice');
    });
  });
}
