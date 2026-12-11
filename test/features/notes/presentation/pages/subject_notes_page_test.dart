import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy_ai/features/notes/presentation/pages/subject_notes_page.dart';

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

void main() {
  late MockNotesCubit notesCubit;

  setUp(() async {
    await sl.reset();
    notesCubit = MockNotesCubit();
    when(() => notesCubit.watch('sub-1')).thenReturn(null);
    when(() => notesCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<NotesCubit>(() => notesCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator in loading state', (tester) async {
    when(() => notesCubit.state)
        .thenReturn(const NotesState(status: NotesStatus.loading));
    whenListen(
      notesCubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(status: NotesStatus.loading),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectNotesPage(subjectId: 'sub-1', subjectName: 'Networks'),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders New note button in empty state', (tester) async {
    when(() => notesCubit.state)
        .thenReturn(const NotesState(status: NotesStatus.success));
    whenListen(
      notesCubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(status: NotesStatus.success),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectNotesPage(subjectId: 'sub-1', subjectName: 'Networks'),
      ),
    );

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'New note'), findsOneWidget);
  });

  testWidgets('renders error state with Retry button when load fails', (
    tester,
  ) async {
    when(() => notesCubit.state).thenReturn(
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection.',
      ),
    );
    whenListen(
      notesCubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection.',
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectNotesPage(subjectId: 'sub-1', subjectName: 'Networks'),
      ),
    );

    expect(find.text('No connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('renders note tiles in success state', (tester) async {
    const note = Note(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'OSI Layers',
      content: 'Application, Presentation, Session...',
    );
    when(
      () => notesCubit.state,
    ).thenReturn(const NotesState(status: NotesStatus.success, notes: [note]));
    whenListen(
      notesCubit,
      const Stream<NotesState>.empty(),
      initialState: const NotesState(
        status: NotesStatus.success,
        notes: [note],
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SubjectNotesPage(subjectId: 'sub-1', subjectName: 'Networks'),
      ),
    );

    expect(find.text('OSI Layers'), findsOneWidget);
  });
}
