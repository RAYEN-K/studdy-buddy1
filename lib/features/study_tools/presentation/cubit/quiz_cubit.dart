import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.failure, errorMessage: f.message));
    } on Object {
      if (isClosed) return;
      emit(
        const QuizState(
          status: QuizStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void selectAnswer(int optionIndex) {
    if (state.status != QuizStatus.inProgress || state.hasAnsweredCurrent) {
      return;
    }
    final question = state.currentQuestion;
    if (question == null) return;

    final isCorrect = optionIndex == question.correctIndex;
    emit(
      state.copyWith(
        selectedOptionIndex: optionIndex,
        score: isCorrect ? state.score + 1 : state.score,
      ),
    );
  }

  void nextQuestion() {
    if (state.status != QuizStatus.inProgress) return;
    if (state.currentIndex + 1 < state.questions.length) {
      emit(
        QuizState(
          status: QuizStatus.inProgress,
          questions: state.questions,
          currentIndex: state.currentIndex + 1,
          score: state.score,
        ),
      );
    } else {
      emit(
        QuizState(
          status: QuizStatus.completed,
          questions: state.questions,
          currentIndex: state.currentIndex,
          score: state.score,
        ),
      );
    }
  }

  void retrySameQuiz() {
    if (state.questions.isEmpty) return;
    emit(QuizState(status: QuizStatus.inProgress, questions: state.questions));
  }
}
