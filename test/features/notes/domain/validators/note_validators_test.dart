import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/notes/domain/validators/note_validators.dart';

void main() {
  group('NoteValidators.validateTitle', () {
    test('returns error when null, empty, or whitespace only', () {
      expect(NoteValidators.validateTitle(null), isNotNull);
      expect(NoteValidators.validateTitle(''), isNotNull);
      expect(NoteValidators.validateTitle('   '), isNotNull);
    });

    test('returns error when longer than 80 characters', () {
      expect(NoteValidators.validateTitle('a' * 81), isNotNull);
    });

    test('returns null when trimmed length is between 1 and 80', () {
      expect(NoteValidators.validateTitle('A'), isNull);
      expect(NoteValidators.validateTitle('  TCP/IP Notes  '), isNull);
      expect(NoteValidators.validateTitle('a' * 80), isNull);
    });
  });

  group('NoteValidators.validateContent', () {
    test('allows empty string up to 20000 characters', () {
      expect(NoteValidators.validateContent(null), isNull);
      expect(NoteValidators.validateContent(''), isNull);
      expect(NoteValidators.validateContent('a' * 20000), isNull);
    });

    test('returns error when exceeding 20000 characters', () {
      expect(NoteValidators.validateContent('a' * 20001), isNotNull);
    });
  });

  test('normalizeTitle trims surrounding whitespace', () {
    expect(NoteValidators.normalizeTitle('  Lecture 1  '), 'Lecture 1');
  });
}
