import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Contract for AI-powered study tools (summary, quiz, flashcards).
abstract interface class StudyAiRepository {
  Future<String> summarize(Note note);

  Future<List<QuizQuestion>> generateQuiz(Note note);

  Future<List<Flashcard>> generateFlashcards(Note note);
}
