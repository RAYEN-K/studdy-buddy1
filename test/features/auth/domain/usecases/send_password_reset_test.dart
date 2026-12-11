import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/send_password_reset.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('normalizes email and calls repository on success', () async {
    when(() => repository.sendPasswordReset(email: 'student@example.com'))
        .thenAnswer((_) async {});

    await useCase(email: '  Student@Example.com ');

    verify(() => repository.sendPasswordReset(email: 'student@example.com'))
        .called(1);
  });

  test(
    'throws ValidationFailure for invalid email without calling repo',
    () async {
      await expectLater(
        () => useCase(email: 'bad'),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(repository);
    },
  );

  test('propagates Failure when repository throws', () async {
    when(() => repository.sendPasswordReset(email: 'student@example.com'))
        .thenThrow(const NetworkFailure('No connection. Try again.'));

    await expectLater(
      () => useCase(email: 'student@example.com'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
