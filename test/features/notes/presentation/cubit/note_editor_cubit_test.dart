import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/note_editor_state.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  const note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'OSI Model',
    content: 'Seven layers',
  );

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit buildCubit() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  blocTest<NoteEditorCubit, NoteEditorState>(
    'loadNote emits [ready] immediately when noteId is null',
    build: buildCubit,
    act: (cubit) => cubit.loadNote(subjectId: 'sub-1'),
    expect: () => const [NoteEditorState(status: NoteEditorStatus.ready)],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'loadNote emits [loading, notFound] when GetNote throws NotFoundFailure',
    build: () {
      when(() => getNote(subjectId: 'sub-1', noteId: 'missing'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      return buildCubit();
    },
    act: (cubit) => cubit.loadNote(subjectId: 'sub-1', noteId: 'missing'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.loading),
      NoteEditorState(
        status: NoteEditorStatus.notFound,
        errorMessage: 'This note was deleted',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote emits [saving, saved] when CreateNote succeeds',
    build: () {
      when(
        () => createNote(
          subjectId: 'sub-1',
          title: 'OSI Model',
          content: 'Seven layers',
        ),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () => const NoteEditorState(status: NoteEditorStatus.ready),
    act: (cubit) => cubit.saveNote(
      subjectId: 'sub-1',
      title: 'OSI Model',
      content: 'Seven layers',
    ),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(status: NoteEditorStatus.saved),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote emits [saving, failure] on ValidationFailure',
    build: () {
      when(() => createNote(subjectId: 'sub-1', title: '', content: 'Body'))
          .thenThrow(const ValidationFailure('Title is required'));
      return buildCubit();
    },
    seed: () => const NoteEditorState(status: NoteEditorStatus.ready),
    act: (cubit) =>
        cubit.saveNote(subjectId: 'sub-1', title: '', content: 'Body'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'Title is required',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'saveNote emits [saving, failure] on repository NetworkFailure',
    build: () {
      when(
        () => updateNote(
          subjectId: 'sub-1',
          noteId: 'note-1',
          title: 'OSI Model',
          content: 'Updated',
        ),
      ).thenThrow(const NetworkFailure('No connection. Try again.'));
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.saveNote(
      subjectId: 'sub-1',
      noteId: 'note-1',
      title: 'OSI Model',
      content: 'Updated',
    ),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(
        status: NoteEditorStatus.failure,
        note: note,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<NoteEditorCubit, NoteEditorState>(
    'deleteNote emits [saving, deleted] when DeleteNote succeeds',
    build: () {
      when(() => deleteNote(subjectId: 'sub-1', noteId: 'note-1'))
          .thenAnswer((_) async {});
      return buildCubit();
    },
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    act: (cubit) => cubit.deleteNote(subjectId: 'sub-1', noteId: 'note-1'),
    expect: () => const [
      NoteEditorState(status: NoteEditorStatus.saving, note: note),
      NoteEditorState(status: NoteEditorStatus.deleted, note: note),
    ],
  );
}
