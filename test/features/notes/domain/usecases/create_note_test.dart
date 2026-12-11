import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/create_note.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late CreateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = CreateNote(repository);
  });

  test('trims title and delegates note creation on success', () async {
    when(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'Lecture 1',
        content: 'Notes body',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 'sub-1',
      title: '  Lecture 1  ',
      content: 'Notes body',
    );

    verify(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'Lecture 1',
        content: 'Notes body',
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when title is empty without calling repo',
    () async {
      await expectLater(
        () => useCase(subjectId: 'sub-1', title: '   ', content: 'Body'),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(repository);
    },
  );

  test('throws ValidationFailure when content exceeds 20000 chars', () async {
    await expectLater(
      () => useCase(subjectId: 'sub-1', title: 'Valid', content: 'a' * 20001),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates Failure when repository throws', () async {
    when(
      () => repository.createNote(
        subjectId: 'sub-1',
        title: 'Valid',
        content: 'Body',
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 'sub-1', title: 'Valid', content: 'Body'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
