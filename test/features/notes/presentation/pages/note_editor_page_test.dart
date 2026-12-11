import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy_ai/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy_ai/features/notes/presentation/pages/note_editor_page.dart';

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  late MockNoteEditorCubit editorCubit;

  setUp(() async {
    await sl.reset();
    editorCubit = MockNoteEditorCubit();
    when(
      () => editorCubit.loadNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
    when(() => editorCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<NoteEditorCubit>(() => editorCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator while loading existing note', (
    tester,
  ) async {
    when(() => editorCubit.state)
        .thenReturn(const NoteEditorState(status: NoteEditorStatus.loading));
    whenListen(
      editorCubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(status: NoteEditorStatus.loading),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: NoteEditorPage(subjectId: 'sub-1', noteId: 'note-1'),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets(
    'renders error state with Retry when existing note fails to load',
    (tester) async {
      when(() => editorCubit.state).thenReturn(
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'No connection.',
        ),
      );
      whenListen(
        editorCubit,
        const Stream<NoteEditorState>.empty(),
        initialState: const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'No connection.',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: NoteEditorPage(subjectId: 'sub-1', noteId: 'note-1'),
        ),
      );

      expect(find.text('No connection.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'shows live character counter and hides Study/Delete for new note',
    (tester) async {
      when(() => editorCubit.state)
          .thenReturn(const NoteEditorState(status: NoteEditorStatus.ready));
      whenListen(
        editorCubit,
        const Stream<NoteEditorState>.empty(),
        initialState: const NoteEditorState(status: NoteEditorStatus.ready),
      );

      await tester.pumpWidget(
        const MaterialApp(home: NoteEditorPage(subjectId: 'sub-1')),
      );

      expect(find.text('0 / 20000'), findsOneWidget);
      expect(find.text('Study'), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Content'),
        'Hello',
      );
      await tester.pump();

      expect(find.text('5 / 20000'), findsOneWidget);
    },
  );

  testWidgets('shows Study and Delete actions when editing existing note', (
    tester,
  ) async {
    const note = Note(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'OSI',
      content: 'Seven layers',
    );
    when(() => editorCubit.state).thenReturn(
      const NoteEditorState(status: NoteEditorStatus.ready, note: note),
    );
    whenListen(
      editorCubit,
      const Stream<NoteEditorState>.empty(),
      initialState: const NoteEditorState(
        status: NoteEditorStatus.ready,
        note: note,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: NoteEditorPage(subjectId: 'sub-1', noteId: 'note-1'),
      ),
    );

    expect(find.text('Study'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.text('12 / 20000'), findsOneWidget);
  });
}
