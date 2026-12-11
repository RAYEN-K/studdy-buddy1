import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/quiz_state.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;

  final note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'TCP/IP',
    content: 'a' * 200,
  );
  final questions = List.generate(
    2,
    (i) => QuizQuestion(
      question: 'Q$i',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 1,
      explanation: 'B is right.',
    ),
  );

  setUp(() {
    generateQuiz = MockGenerateQuiz();
  });

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, inProgress] on success',
    build: () {
      when(() => generateQuiz(note)).thenAnswer((_) async => questions);
      return QuizCubit(generateQuiz);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.inProgress, questions: questions),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'selectAnswer scores right and wrong answers and completes quiz',
    build: () => QuizCubit(generateQuiz),
    seed: () => QuizState(status: QuizStatus.inProgress, questions: questions),
    act: (cubit) {
      cubit.selectAnswer(1); // correct -> score 1
      cubit.nextQuestion();
      cubit.selectAnswer(0); // wrong -> score 1
      cubit.nextQuestion();
    },
    expect: () => [
      QuizState(
        status: QuizStatus.inProgress,
        questions: questions,
        currentIndex: 0,
        selectedOptionIndex: 1,
        score: 1,
      ),
      QuizState(
        status: QuizStatus.inProgress,
        questions: questions,
        currentIndex: 1,
        score: 1,
      ),
      QuizState(
        status: QuizStatus.inProgress,
        questions: questions,
        currentIndex: 1,
        selectedOptionIndex: 0,
        score: 1,
      ),
      QuizState(
        status: QuizStatus.completed,
        questions: questions,
        currentIndex: 1,
        score: 1,
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'generate emits [loading, failure] on AiFailure',
    build: () {
      when(() => generateQuiz(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return QuizCubit(generateQuiz);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      QuizState(status: QuizStatus.loading),
      QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );
}
