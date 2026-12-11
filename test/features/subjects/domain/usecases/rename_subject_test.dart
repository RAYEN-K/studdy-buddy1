import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/rename_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = RenameSubject(repository);
  });

  test('trims name and delegates rename to repository', () async {
    when(
      () =>
          repository.renameSubject(subjectId: 'sub-1', name: 'Linear Algebra'),
    ).thenAnswer((_) async {});

    await useCase(subjectId: 'sub-1', name: '  Linear Algebra  ');

    verify(
      () =>
          repository.renameSubject(subjectId: 'sub-1', name: 'Linear Algebra'),
    ).called(1);
  });

  test('throws ValidationFailure when name is invalid', () async {
    await expectLater(
      () => useCase(subjectId: 'sub-1', name: ''),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.renameSubject(subjectId: 'sub-1', name: 'Physics'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(subjectId: 'sub-1', name: 'Physics'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
