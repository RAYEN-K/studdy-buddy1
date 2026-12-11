import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/study_tools/data/parsers/study_ai_parser.dart';

void main() {
  group('StudyAiParser.parseQuiz', () {
    test('parses valid JSON with 5 questions into QuizQuestions', () {
      final raw = jsonEncode({
        'questions': List.generate(
          5,
          (i) => {
            'question': 'Question $i?',
            'options': ['Opt A', 'Opt B', 'Opt C', 'Opt D'],
            'correctIndex': i % 4,
            'explanation': 'Because option ${i % 4} is right.',
          },
        ),
      });

      final questions = StudyAiParser.parseQuiz(raw);

      expect(questions, hasLength(5));
      expect(questions.first.question, 'Question 0?');
      expect(questions.first.options, ['Opt A', 'Opt B', 'Opt C', 'Opt D']);
      expect(questions.first.correctIndex, 0);
    });

    test('throws AiFailure when JSON is malformed', () {
      expect(
        () => StudyAiParser.parseQuiz('not-json'),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure when question count is not 5', () {
      final raw = jsonEncode({
        'questions': [
          {
            'question': 'Only one?',
            'options': ['A', 'B', 'C', 'D'],
            'correctIndex': 0,
            'explanation': 'Reason.',
          },
        ],
      });

      expect(() => StudyAiParser.parseQuiz(raw), throwsA(isA<AiFailure>()));
    });

    test('throws AiFailure when correctIndex is out of range', () {
      final raw = jsonEncode({
        'questions': List.generate(
          5,
          (i) => {
            'question': 'Question $i?',
            'options': ['A', 'B', 'C', 'D'],
            'correctIndex': 4,
            'explanation': 'Reason.',
          },
        ),
      });

      expect(() => StudyAiParser.parseQuiz(raw), throwsA(isA<AiFailure>()));
    });
  });

  group('StudyAiParser.parseFlashcards', () {
    test('parses valid JSON with 8 flashcards into Flashcards', () {
      final raw = jsonEncode({
        'cards': List.generate(
          8,
          (i) => {'front': 'Term $i', 'back': 'Definition $i'},
        ),
      });

      final cards = StudyAiParser.parseFlashcards(raw);

      expect(cards, hasLength(8));
      expect(cards.first.front, 'Term 0');
      expect(cards.first.back, 'Definition 0');
    });

    test('throws AiFailure when card count is not 8 or JSON is invalid', () {
      expect(
        () => StudyAiParser.parseFlashcards('{bad'),
        throwsA(isA<AiFailure>()),
      );

      final tooFew = jsonEncode({
        'cards': [
          {'front': 'Only', 'back': 'One'},
        ],
      });
      expect(
        () => StudyAiParser.parseFlashcards(tooFew),
        throwsA(isA<AiFailure>()),
      );
    });

    test(
      'accepts 30-word back and throws AiFailure when back exceeds 30 words',
      () {
        final thirtyWords = List.filled(30, 'word').join(' ');
        final valid = jsonEncode({
          'cards': List.generate(
            8,
            (i) => {'front': 'Term $i', 'back': thirtyWords},
          ),
        });
        expect(StudyAiParser.parseFlashcards(valid), hasLength(8));

        final thirtyOneWords = List.filled(31, 'word').join(' ');
        final tooLong = jsonEncode({
          'cards': List.generate(
            8,
            (i) => {
              'front': 'Term $i',
              'back': i == 0 ? thirtyOneWords : 'Short',
            },
          ),
        });
        expect(
          () => StudyAiParser.parseFlashcards(tooLong),
          throwsA(isA<AiFailure>()),
        );
      },
    );
  });

  group('StudyAiParser.parseSummary', () {
    test('parses 3 to 6 bullet lines (-, *, •) and normalizes prefix', () {
      const raw = '- First point\n* Second point\n• Third point\n\n- Fourth';

      final summary = StudyAiParser.parseSummary(raw);

      expect(summary, '- First point\n- Second point\n- Third point\n- Fourth');
    });

    test('throws AiFailure when fewer than 3 or more than 6 bullets', () {
      expect(
        () => StudyAiParser.parseSummary('- One\n- Two'),
        throwsA(isA<AiFailure>()),
      );

      final sevenBullets = List.generate(7, (i) => '- Bullet $i').join('\n');
      expect(
        () => StudyAiParser.parseSummary(sevenBullets),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure on empty summary or non-bullet lines', () {
      expect(() => StudyAiParser.parseSummary(''), throwsA(isA<AiFailure>()));
      expect(
        () => StudyAiParser.parseSummary('Intro line\n- A\n- B\n- C'),
        throwsA(isA<AiFailure>()),
      );
    });
  });
}
