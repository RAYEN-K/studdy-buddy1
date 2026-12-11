import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/subjects/domain/validators/subject_validators.dart';

void main() {
  group('SubjectValidators.validateName', () {
    test('returns error when null, empty, or whitespace only', () {
      expect(SubjectValidators.validateName(null), isNotNull);
      expect(SubjectValidators.validateName(''), isNotNull);
      expect(SubjectValidators.validateName('   '), isNotNull);
    });

    test('returns error when longer than 40 characters', () {
      expect(SubjectValidators.validateName('a' * 41), isNotNull);
    });

    test('returns null when trimmed length is between 1 and 40', () {
      expect(SubjectValidators.validateName('A'), isNull);
      expect(SubjectValidators.validateName('  Algebra  '), isNull);
      expect(SubjectValidators.validateName('a' * 40), isNull);
    });
  });

  test('normalizeName trims surrounding whitespace', () {
    expect(SubjectValidators.normalizeName('  Networks  '), 'Networks');
  });
}
