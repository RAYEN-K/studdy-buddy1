import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../parsers/study_ai_parser.dart';

/// Firebase AI Logic (Gemini Developer API) implementation of [StudyAiRepository].
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._firebaseAi);

  final FirebaseAI _firebaseAi;

  static const String _summaryPrompt =
      'Summarize the student note below into 3 to 6 concise bullet points. '
      'Output only bullet lines starting with "- ". '
      'Reply in the same language as the note.';

  static const String _quizPrompt =
      'Create a 5-question multiple-choice quiz based strictly on the student '
      'note below. Each question must have 4 options, 1 correctIndex (0-3), and '
      'a one-sentence explanation. Reply in the same language as the note.';

  static const String _flashcardsPrompt =
      'Create 8 study flashcards based strictly on the student note below. '
      'Each card has a front (question or term) and a concise back (answer in '
      'at most 30 words). Reply in the same language as the note.';

  static final Schema _quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        minItems: AiConfig.quizSize,
        maxItems: AiConfig.quizSize,
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(
              minItems: 4,
              maxItems: 4,
              items: Schema.string(),
            ),
            'correctIndex': Schema.integer(minimum: 0, maximum: 3),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        minItems: AiConfig.flashcardCount,
        maxItems: AiConfig.flashcardCount,
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  String _requireModelName() {
    final model = AiConfig.model.trim();
    if (model.isEmpty) {
      throw const AiFailure('AI model is not configured yet.');
    }
    return model;
  }

  /// Sends only the note's title and content (AC12: no user email or uid).
  Content _buildNotePrompt(String instruction, Note note) {
    return Content.text(
      '$instruction\n\nTitle: ${note.title}\n\nNote:\n${note.content}',
    );
  }

  static bool _isBusyError(Object error) {
    if (error is QuotaExceeded || error is ServerException) {
      return true;
    }
    final message = error.toString().toLowerCase();
    return message.contains('quota') ||
        message.contains('unavailable') ||
        message.contains('resource_exhausted') ||
        message.contains('rate limit') ||
        message.contains('too many requests') ||
        message.contains('overloaded') ||
        message.contains('429') ||
        message.contains('503');
  }

  /// Maps SDK/network exceptions during generation to user-safe [AiFailure]s.
  static AiFailure mapGenerationError(Object error) {
    if (_isBusyError(error)) {
      return const AiFailure('AI is busy right now. Try again later.');
    }
    return const AiFailure(StudyAiParser.invalidResponseMessage);
  }

  @override
  Future<String> summarize(Note note) async {
    final modelName = _requireModelName();
    try {
      final model = _firebaseAi.generativeModel(model: modelName);
      final response = await model.generateContent([
        _buildNotePrompt(_summaryPrompt, note),
      ]);
      final text = response.text?.trim() ?? '';
      return StudyAiParser.parseSummary(text);
    } on AiFailure {
      rethrow;
    } catch (error) {
      throw mapGenerationError(error);
    }
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    final modelName = _requireModelName();
    try {
      final model = _firebaseAi.generativeModel(
        model: modelName,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: _quizSchema,
        ),
      );
      final response = await model.generateContent([
        _buildNotePrompt(_quizPrompt, note),
      ]);
      final text = response.text ?? '';
      return StudyAiParser.parseQuiz(text);
    } on AiFailure {
      rethrow;
    } catch (error) {
      throw mapGenerationError(error);
    }
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    final modelName = _requireModelName();
    try {
      final model = _firebaseAi.generativeModel(
        model: modelName,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: _flashcardsSchema,
        ),
      );
      final response = await model.generateContent([
        _buildNotePrompt(_flashcardsPrompt, note),
      ]);
      final text = response.text ?? '';
      return StudyAiParser.parseFlashcards(text);
    } on AiFailure {
      rethrow;
    } catch (error) {
      throw mapGenerationError(error);
    }
  }
}
