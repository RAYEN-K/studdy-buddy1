import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';

/// Generates a 5-question multiple-choice quiz from a note.
class GenerateQuiz {
  const GenerateQuiz(this._aiRepository);

  final StudyAiRepository _aiRepository;

  Future<List<QuizQuestion>> call(Note note) {
    if (note.content.trim().length < AiConfig.minNoteLength) {
      throw const ValidationFailure(
        'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
      );
    }

    return _aiRepository.generateQuiz(note);
  }
}
