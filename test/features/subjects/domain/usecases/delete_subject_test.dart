import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/delete_subject.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late DeleteSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = DeleteSubject(repository);
  });

  test('delegates deleteSubject to repository on success', () async {
    when(() => repository.deleteSubject('sub-1')).thenAnswer((_) async {});

    await useCase('sub-1');

    verify(() => repository.deleteSubject('sub-1')).called(1);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.deleteSubject('sub-1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase('sub-1'), throwsA(isA<NetworkFailure>()));
  });
}
