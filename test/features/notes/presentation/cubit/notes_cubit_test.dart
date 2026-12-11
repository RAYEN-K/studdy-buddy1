import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/notes_state.dart';

class MockWatchNotes extends Mock implements WatchNotes {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockWatchNotes watchNotes;
  late MockDeleteNote deleteNote;

  const note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'TCP vs UDP',
    content: 'TCP is connection-oriented.',
  );

  setUp(() {
    watchNotes = MockWatchNotes();
    deleteNote = MockDeleteNote();
  });

  blocTest<NotesCubit, NotesState>(
    'watch emits [loading, success] when WatchNotes emits notes',
    build: () {
      when(() => watchNotes('sub-1')).thenAnswer((_) => Stream.value([note]));
      return NotesCubit(watchNotes, deleteNote);
    },
    act: (cubit) => cubit.watch('sub-1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.success, notes: [note]),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'watch emits [loading, failure] when WatchNotes emits NetworkFailure',
    build: () {
      when(
        () => watchNotes('sub-1'),
      ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));
      return NotesCubit(watchNotes, deleteNote);
    },
    act: (cubit) => cubit.watch('sub-1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.failure, errorMessage: 'No connection.'),
    ],
  );
}
