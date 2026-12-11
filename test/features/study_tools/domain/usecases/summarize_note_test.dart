import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy_ai/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/summarize_note.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late MockNotesRepository notesRepository;
  late SummarizeNote useCase;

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

  setUp(() {
    aiRepository = MockStudyAiRepository();
    notesRepository = MockNotesRepository();
    useCase = SummarizeNote(aiRepository, notesRepository);
  });

  test('generates summary and saves it via NotesRepository', () async {
    when(() => aiRepository.summarize(longNote))
        .thenAnswer((_) async => '- Point 1\n- Point 2');
    when(
      () => notesRepository.updateSummary(
        subjectId: 'sub-1',
        noteId: 'note-1',
        summary: '- Point 1\n- Point 2',
      ),
    ).thenAnswer((_) async {});

    final result = await useCase(longNote);

    expect(result, '- Point 1\n- Point 2');
    verify(() => aiRepository.summarize(longNote)).called(1);
    verify(
      () => notesRepository.updateSummary(
        subjectId: 'sub-1',
        noteId: 'note-1',
        summary: '- Point 1\n- Point 2',
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when note is shorter than 200 chars',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(aiRepository);
      verifyZeroInteractions(notesRepository);
    },
  );

  test(
    'propagates AiFailure without saving when AI generation fails',
    () async {
      when(() => aiRepository.summarize(longNote))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

      await expectLater(() => useCase(longNote), throwsA(isA<AiFailure>()));

      verifyZeroInteractions(notesRepository);
    },
  );
}
