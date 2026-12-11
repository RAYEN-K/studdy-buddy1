import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy_ai/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy_ai/features/subjects/domain/usecases/watch_subjects.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late WatchSubjects useCase;

  const subject = Subject(
    id: 'sub-1',
    name: 'Networks',
    colorValue: 0xFF4F46E5,
  );

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = WatchSubjects(repository);
  });

  test('emits subject list stream from repository', () async {
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.value([subject]));

    await expectLater(
      useCase(),
      emitsInOrder([
        [subject],
        emitsDone,
      ]),
    );
  });

  test('forwards stream errors from repository', () async {
    when(() => repository.watchSubjects())
        .thenAnswer((_) => Stream.error(const NetworkFailure('No connection')));

    await expectLater(useCase(), emitsError(isA<NetworkFailure>()));
  });
}
