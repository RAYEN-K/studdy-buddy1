import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/pages/study_hub_page.dart';

class _MockGetNote extends Mock implements GetNote {}

class _MockStudyHubCubit extends MockCubit<StudyHubState>
    implements StudyHubCubit {}

class _MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class _MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class _MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  late _MockGetNote mockGetNote;
  late _MockStudyHubCubit mockStudyHubCubit;
  late _MockSummaryCubit mockSummaryCubit;
  late _MockQuizCubit mockQuizCubit;
  late _MockFlashcardsCubit mockFlashcardsCubit;

  const sampleNote = Note(
    id: 'note-1',
    subjectId: 'subj-1',
    title: 'Sample Note',
    content: 'This note has enough content to study effectively.',
  );

  setUpAll(() {
    registerFallbackValue(sampleNote);
  });

  setUp(() async {
    await sl.reset();
    mockGetNote = _MockGetNote();
    mockStudyHubCubit = _MockStudyHubCubit();
    mockSummaryCubit = _MockSummaryCubit();
    mockQuizCubit = _MockQuizCubit();
    mockFlashcardsCubit = _MockFlashcardsCubit();

    when(() => mockSummaryCubit.loadFromNote(any())).thenReturn(null);
    when(() => mockSummaryCubit.state).thenReturn(const SummaryState());
    when(() => mockQuizCubit.state).thenReturn(const QuizState());
    when(() => mockFlashcardsCubit.state).thenReturn(const FlashcardsState());

    sl.registerFactory<StudyHubCubit>(() => mockStudyHubCubit);
    sl.registerFactory<SummaryCubit>(() => mockSummaryCubit);
    sl.registerFactory<QuizCubit>(() => mockQuizCubit);
    sl.registerFactory<FlashcardsCubit>(() => mockFlashcardsCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget buildSubject(Widget child) {
    return MaterialApp(home: child);
  }

  testWidgets('renders error message and Retry button on failure', (
    tester,
  ) async {
    const failureMessage = 'Failed to load note.';
    when(() => mockStudyHubCubit.state).thenReturn(
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: failureMessage,
      ),
    );
    when(
      () => mockStudyHubCubit.loadNote(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});

    await tester.pumpWidget(
      buildSubject(const StudyHubPage(subjectId: 'subj-1', noteId: 'note-1')),
    );

    expect(find.text(failureMessage), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);

    clearInteractions(mockStudyHubCubit);
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    verify(
      () => mockStudyHubCubit.loadNote(subjectId: 'subj-1', noteId: 'note-1'),
    ).called(1);
  });

  testWidgets('renders tabs when note is loaded', (tester) async {
    when(() => mockStudyHubCubit.state).thenReturn(
      const StudyHubState(status: StudyHubStatus.loaded, note: sampleNote),
    );

    await tester.pumpWidget(
      buildSubject(
        const StudyHubPage(
          subjectId: 'subj-1',
          noteId: 'note-1',
          initialNote: sampleNote,
        ),
      ),
    );

    expect(find.text('Sample Note'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Flashcards'), findsOneWidget);
  });

  test(
    'StudyHubCubit emits loading then loaded when GetNote succeeds',
    () async {
      when(() => mockGetNote(subjectId: 'subj-1', noteId: 'note-1'))
          .thenAnswer((_) async => sampleNote);

      final cubit = StudyHubCubit(mockGetNote);
      expectLater(
        cubit.stream,
        emitsInOrder([
          const StudyHubState(status: StudyHubStatus.loading),
          const StudyHubState(status: StudyHubStatus.loaded, note: sampleNote),
        ]),
      );

      await cubit.loadNote(subjectId: 'subj-1', noteId: 'note-1');
      await cubit.close();
    },
  );

  test(
    'StudyHubCubit emits loading then failure when GetNote throws Failure',
    () async {
      when(() => mockGetNote(subjectId: 'subj-1', noteId: 'note-1'))
          .thenThrow(const NotFoundFailure('Note not found'));

      final cubit = StudyHubCubit(mockGetNote);
      expectLater(
        cubit.stream,
        emitsInOrder([
          const StudyHubState(status: StudyHubStatus.loading),
          const StudyHubState(
            status: StudyHubStatus.failure,
            errorMessage: 'Note not found',
          ),
        ]),
      );

      await cubit.loadNote(subjectId: 'subj-1', noteId: 'note-1');
      await cubit.close();
    },
  );
}
