import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/domain/repositories/notes_repository.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/watch_notes.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late WatchNotes useCase;

  const note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'OSI Layers',
    content: 'Seven layers of networking.',
  );

  setUp(() {
    repository = MockNotesRepository();
    useCase = WatchNotes(repository);
  });

  test('emits notes stream for subject from repository', () async {
    when(() => repository.watchNotes('sub-1'))
        .thenAnswer((_) => Stream.value([note]));

    await expectLater(
      useCase('sub-1'),
      emitsInOrder([
        [note],
        emitsDone,
      ]),
    );
  });

  test('forwards stream errors from repository', () async {
    when(() => repository.watchNotes('sub-1'))
        .thenAnswer((_) => Stream.error(const NetworkFailure('No connection')));

    await expectLater(useCase('sub-1'), emitsError(isA<NetworkFailure>()));
  });
}
