import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy_ai/features/subjects/presentation/pages/subjects_page.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late MockSubjectsCubit subjectsCubit;

  setUp(() async {
    await sl.reset();
    subjectsCubit = MockSubjectsCubit();
    when(() => subjectsCubit.watch()).thenReturn(null);
    when(() => subjectsCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator in loading state', (tester) async {
    when(() => subjectsCubit.state)
        .thenReturn(const SubjectsState(status: SubjectsStatus.loading));
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(status: SubjectsStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders Create your first subject button in empty state', (
    tester,
  ) async {
    when(() => subjectsCubit.state)
        .thenReturn(const SubjectsState(status: SubjectsStatus.success));
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(status: SubjectsStatus.success),
    );

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));

    expect(find.text('Create your first subject'), findsOneWidget);
  });

  testWidgets('renders error state with Retry button when load fails', (
    tester,
  ) async {
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    );
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));

    expect(find.text('No connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('renders subject tiles in success state', (tester) async {
    const subject = Subject(
      id: 'sub-1',
      name: 'Networks',
      colorValue: 0xFF4F46E5,
    );
    when(() => subjectsCubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
    );
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(
        status: SubjectsStatus.success,
        subjects: [subject],
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));

    expect(find.text('Networks'), findsOneWidget);
  });
}
