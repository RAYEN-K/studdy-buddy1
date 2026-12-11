import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/update_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late UpdateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = UpdateNote(repository);
  });

  test('trims title and delegates note update on success', () async {
    when(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'Updated title',
        content: 'Updated body',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 'sub-1',
      noteId: 'note-1',
      title: '  Updated title  ',
      content: 'Updated body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'Updated title',
        content: 'Updated body',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when title is invalid', () async {
    await expectLater(
      () => useCase(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: '',
        content: 'Body',
      ),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates Failure when repository throws', () async {
    when(
      () => repository.updateNote(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'Title',
        content: 'Body',
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(
        subjectId: 'sub-1',
        noteId: 'note-1',
        title: 'Title',
        content: 'Body',
      ),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
