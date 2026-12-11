import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';

/// Generates 8 question/answer flashcards from a note.
class GenerateFlashcards {
  const GenerateFlashcards(this._aiRepository);

  final StudyAiRepository _aiRepository;

  Future<List<Flashcard>> call(Note note) {
    if (note.content.trim().length < AiConfig.minNoteLength) {
      throw const ValidationFailure(
        'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
      );
    }

    return _aiRepository.generateFlashcards(note);
  }
}
