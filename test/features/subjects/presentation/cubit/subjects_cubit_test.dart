import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/constants/subject_palette.dart';
import 'package:studybuddy_ai/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_state.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockCountSubjectNotes countSubjectNotes;
  late MockDeleteSubject deleteSubject;

  final subject = Subject(
    id: 'sub-1',
    name: 'Networks',
    colorValue: SubjectPalette.colors.first,
  );

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    countSubjectNotes = MockCountSubjectNotes();
    deleteSubject = MockDeleteSubject();
  });

  SubjectsCubit buildCubit() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    countSubjectNotes,
    deleteSubject,
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'watch emits [loading, success] when WatchSubjects emits subjects',
    build: () {
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
      return buildCubit();
    },
    act: (cubit) => cubit.watch(),
    expect: () => [
      const SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'watch emits [loading, failure] when WatchSubjects emits NetworkFailure',
    build: () {
      when(
        () => watchSubjects(),
      ).thenAnswer((_) => Stream.error(const NetworkFailure('No connection.')));
      return buildCubit();
    },
    act: (cubit) => cubit.watch(),
    expect: () => const [
      SubjectsState(status: SubjectsStatus.loading),
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'No connection.',
      ),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'createSubject emits isSubmitting true then false on success',
    build: () {
      when(
        () => createSubject(
          name: 'Algebra',
          colorValue: SubjectPalette.colors.first,
        ),
      ).thenAnswer((_) async {});
      return buildCubit();
    },
    act: (cubit) => cubit.createSubject(
      name: 'Algebra',
      colorValue: SubjectPalette.colors.first,
    ),
    expect: () => const [
      SubjectsState(isSubmitting: true),
      SubjectsState(status: SubjectsStatus.success, isSubmitting: false),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'deleteSubject emits failure when DeleteSubject throws',
    build: () {
      when(() => deleteSubject('sub-1'))
          .thenThrow(const NetworkFailure('Delete failed'));
      return buildCubit();
    },
    seed: () =>
        SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
    act: (cubit) => cubit.deleteSubject('sub-1'),
    expect: () => [
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [subject],
        isSubmitting: true,
      ),
      SubjectsState(
        status: SubjectsStatus.failure,
        subjects: [subject],
        isSubmitting: false,
        errorMessage: 'Delete failed',
      ),
    ],
  );
}
