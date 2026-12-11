import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/widgets/summary_tab.dart';

class _MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

void main() {
  late _MockSummaryCubit summaryCubit;

  setUp(() {
    summaryCubit = _MockSummaryCubit();
    when(() => summaryCubit.state).thenReturn(const SummaryState());
  });

  testWidgets('disables Generate summary and shows hint for short note', (
    tester,
  ) async {
    const shortNote = Note(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'Short',
      content: 'Too short',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SummaryCubit>.value(
            value: summaryCubit,
            child: const SummaryTab(note: shortNote),
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate summary'),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
  });

  testWidgets('enables Generate summary when note has at least 200 chars', (
    tester,
  ) async {
    final longNote = Note(
      id: 'note-1',
      subjectId: 'sub-1',
      title: 'Long',
      content: 'a' * 200,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SummaryCubit>.value(
            value: summaryCubit,
            child: SummaryTab(note: longNote),
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate summary'),
    );
    expect(button.onPressed, isNotNull);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsNothing,
    );
  });
}
