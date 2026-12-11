import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/constants/subject_palette.dart';
import 'package:studybuddy_ai/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/create_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = CreateSubject(repository);
  });

  test('trims name and delegates creation to repository on success', () async {
    final color = SubjectPalette.colors.first;
    when(() => repository.createSubject(name: 'Algebra', colorValue: color))
        .thenAnswer((_) async {});

    await useCase(name: '  Algebra  ', colorValue: color);

    verify(() => repository.createSubject(name: 'Algebra', colorValue: color))
        .called(1);
  });

  test(
    'throws ValidationFailure when name is empty without calling repo',
    () async {
      await expectLater(
        () => useCase(name: '   ', colorValue: SubjectPalette.colors.first),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(repository);
    },
  );

  test('throws ValidationFailure when color is not in fixed palette', () async {
    await expectLater(
      () => useCase(name: 'Algebra', colorValue: 0xFF000000),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates Failure when repository throws', () async {
    final color = SubjectPalette.colors.first;
    when(() => repository.createSubject(name: 'Algebra', colorValue: color))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(name: 'Algebra', colorValue: color),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
