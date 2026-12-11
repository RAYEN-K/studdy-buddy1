import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/delete_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late DeleteNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = DeleteNote(repository);
  });

  test('delegates deleteNote to repository on success', () async {
    when(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
        .thenAnswer((_) async {});

    await useCase(subjectId: 'sub-1', noteId: 'note-1');

    verify(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
        .called(1);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 'sub-1', noteId: 'note-1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
