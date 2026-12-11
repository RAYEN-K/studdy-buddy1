import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy_ai/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/generate_flashcards.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late GenerateFlashcards useCase;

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
  final cards = List.generate(
    8,
    (i) => Flashcard(front: 'Front $i', back: 'Back $i'),
  );

  setUp(() {
    aiRepository = MockStudyAiRepository();
    useCase = GenerateFlashcards(aiRepository);
  });

  test('returns 8 Flashcards from StudyAiRepository', () async {
    when(() => aiRepository.generateFlashcards(longNote))
        .thenAnswer((_) async => cards);

    final result = await useCase(longNote);

    expect(result, cards);
    verify(() => aiRepository.generateFlashcards(longNote)).called(1);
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
    when(() => aiRepository.generateFlashcards(longNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));
  });
}
