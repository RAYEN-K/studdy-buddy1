import 'dart:convert';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';

/// Defensive JSON and structured-text parser/validator for Gemini responses.
abstract final class StudyAiParser {
  static const String invalidResponseMessage =
      "AI couldn't generate this. Try again.";
  static const int minSummaryBullets = 3;
  static const int maxSummaryBullets = 6;
  static const int maxFlashcardBackWords = 30;

  static final RegExp _bulletPrefixPattern = RegExp(r'^\s*(?:[-*•])\s+(.+)$');
  static final RegExp _whitespacePattern = RegExp(r'\s+');

  /// Validates that [rawSummary] contains between 3 and 6 bullet lines
  /// (`- `, `* `, or `• `) and normalizes them into clean bullet lines.
  static String parseSummary(String rawSummary) {
    final lines = rawSummary.split('\n');
    final bullets = <String>[];

    for (final line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty) {
        continue;
      }

      final match = _bulletPrefixPattern.firstMatch(trimmedLine);
      if (match == null) {
        throw const AiFailure(invalidResponseMessage);
      }

      final bulletText = match.group(1)?.trim() ?? '';
      if (bulletText.isEmpty) {
        throw const AiFailure(invalidResponseMessage);
      }

      bullets.add('- $bulletText');
    }

    if (bullets.length < minSummaryBullets ||
        bullets.length > maxSummaryBullets) {
      throw const AiFailure(invalidResponseMessage);
    }

    return bullets.join('\n');
  }

  static List<QuizQuestion> parseQuiz(String rawJson) {
    final decoded = _decodeMap(rawJson);
    final rawQuestions = decoded['questions'];
    if (rawQuestions is! List || rawQuestions.length != AiConfig.quizSize) {
      throw const AiFailure(invalidResponseMessage);
    }

    final result = <QuizQuestion>[];
    for (final item in rawQuestions) {
      if (item is! Map) {
        throw const AiFailure(invalidResponseMessage);
      }
      final question = item['question'];
      final options = item['options'];
      final correctIndex = item['correctIndex'];
      final explanation = item['explanation'];

      if (question is! String || question.trim().isEmpty) {
        throw const AiFailure(invalidResponseMessage);
      }
      if (options is! List || options.length != 4) {
        throw const AiFailure(invalidResponseMessage);
      }
      final parsedOptions = <String>[];
      for (final opt in options) {
        if (opt is! String || opt.trim().isEmpty) {
          throw const AiFailure(invalidResponseMessage);
        }
        parsedOptions.add(opt.trim());
      }
      if (correctIndex is! int || correctIndex < 0 || correctIndex > 3) {
        throw const AiFailure(invalidResponseMessage);
      }
      if (explanation is! String || explanation.trim().isEmpty) {
        throw const AiFailure(invalidResponseMessage);
      }

      result.add(
        QuizQuestion(
          question: question.trim(),
          options: parsedOptions,
          correctIndex: correctIndex,
          explanation: explanation.trim(),
        ),
      );
    }
    return result;
  }

  static List<Flashcard> parseFlashcards(String rawJson) {
    final decoded = _decodeMap(rawJson);
    final rawCards = decoded['cards'];
    if (rawCards is! List || rawCards.length != AiConfig.flashcardCount) {
      throw const AiFailure(invalidResponseMessage);
    }

    final result = <Flashcard>[];
    for (final item in rawCards) {
      if (item is! Map) {
        throw const AiFailure(invalidResponseMessage);
      }
      final rawFront = item['front'];
      final rawBack = item['back'];
      if (rawFront is! String || rawBack is! String) {
        throw const AiFailure(invalidResponseMessage);
      }

      final trimmedFront = rawFront.trim();
      final trimmedBack = rawBack.trim();
      if (trimmedFront.isEmpty || trimmedBack.isEmpty) {
        throw const AiFailure(invalidResponseMessage);
      }

      final wordCount = trimmedBack.split(_whitespacePattern).length;
      if (wordCount > maxFlashcardBackWords) {
        throw const AiFailure(invalidResponseMessage);
      }

      result.add(Flashcard(front: trimmedFront, back: trimmedBack));
    }
    return result;
  }

  static Map<String, dynamic> _decodeMap(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      throw const AiFailure(invalidResponseMessage);
    } on FormatException {
      throw const AiFailure(invalidResponseMessage);
    }
  }
}
