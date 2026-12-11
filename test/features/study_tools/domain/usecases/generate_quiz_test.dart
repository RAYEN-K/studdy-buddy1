import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy_ai/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/generate_quiz.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late GenerateQuiz useCase;

  final longNote = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'TCP/IP',
    content: 'a' * 200,
  );
  const shortNote = Note(
    id: 'note-2',
    subjectId: 'sub-1',
    title: 'Short',
    content: 'Too short',
  );
  final questions = List.generate(
    5,
    (i) => QuizQuestion(
      question: 'Q$i',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      explanation: 'Because A.',
    ),
  );

  setUp(() {
    aiRepository = MockStudyAiRepository();
    useCase = GenerateQuiz(aiRepository);
  });

  test('returns 5 QuizQuestions from StudyAiRepository', () async {
    when(() => aiRepository.generateQuiz(longNote))
        .thenAnswer((_) async => questions);

    final result = await useCase(longNote);

    expect(result, questions);
    verify(() => aiRepository.generateQuiz(longNote)).called(1);
  });

  test(
    'throws ValidationFailure when note is shorter than 200 chars',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(aiRepository);
    },
  );

  test('propagates AiFailure when StudyAiRepository throws', () async {
    when(() => aiRepository.generateQuiz(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));
  });
}
