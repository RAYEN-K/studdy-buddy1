import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_state.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockSummarizeNote summarizeNote;

  final note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'TCP/IP',
    content: 'a' * 200,
  );

  setUp(() {
    summarizeNote = MockSummarizeNote();
  });

  test(
    'loadFromNote detects outdated summary when updatedAt > summaryUpdatedAt',
    () {
      final cubit = SummaryCubit(summarizeNote);
      final outdatedNote = Note(
        id: 'note-1',
        subjectId: 'sub-1',
        title: 'TCP/IP',
        content: 'a' * 200,
        summary: '- Old summary',
        summaryUpdatedAt: DateTime(2026, 12, 8, 10, 0),
        updatedAt: DateTime(2026, 12, 8, 11, 0),
      );

      cubit.loadFromNote(outdatedNote);

      expect(cubit.state.status, SummaryStatus.success);
      expect(cubit.state.summary, '- Old summary');
      expect(cubit.state.isNoteOutdated, isTrue);
      cubit.close();
    },
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, success] when SummarizeNote succeeds',
    build: () {
      when(() => summarizeNote(note)).thenAnswer((_) async => '- Point 1');
      return SummaryCubit(summarizeNote);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading),
      isA<SummaryState>()
          .having((s) => s.status, 'status', SummaryStatus.success)
          .having((s) => s.summary, 'summary', '- Point 1')
          .having((s) => s.isNoteOutdated, 'isNoteOutdated', false),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, failure] when SummarizeNote throws AiFailure',
    build: () {
      when(() => summarizeNote(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return SummaryCubit(summarizeNote);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      SummaryState(status: SummaryStatus.loading),
      SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'generate emits [loading, failure] when SummarizeNote throws unexpected error',
    build: () {
      when(() => summarizeNote(note)).thenThrow(StateError('unexpected'));
      return SummaryCubit(summarizeNote);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      SummaryState(status: SummaryStatus.loading),
      SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );
}
