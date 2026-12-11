import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/count_subject_notes.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late CountSubjectNotes useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = CountSubjectNotes(repository);
  });

  test('returns note count from repository', () async {
    when(() => repository.countSubjectNotes('sub-1'))
        .thenAnswer((_) async => 4);

    expect(await useCase('sub-1'), 4);
  });

  test('propagates Failure when repository throws', () async {
    when(() => repository.countSubjectNotes('sub-1'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(() => useCase('sub-1'), throwsA(isA<NetworkFailure>()));
  });
}
