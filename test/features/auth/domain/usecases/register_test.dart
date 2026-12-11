import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/register.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = Register(repository);
  });

  test('normalizes inputs and returns AppUser on success', () async {
    when(
      () => repository.register(
        displayName: 'Alice',
        email: 'student@example.com',
        password: 'password123',
      ),
    ).thenAnswer((_) async => user);

    final result = await useCase(
      displayName: '  Alice  ',
      email: '  Student@Example.com ',
      password: 'password123',
    );

    expect(result, user);
    verify(
      () => repository.register(
        displayName: 'Alice',
        email: 'student@example.com',
        password: 'password123',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when name or password is invalid', () async {
    await expectLater(
      () => useCase(
        displayName: 'A',
        email: 'student@example.com',
        password: 'short',
      ),
      throwsA(isA<ValidationFailure>()),
    );

    verifyZeroInteractions(repository);
  });

  test('propagates AuthFailure when email is already in use', () async {
    when(
      () => repository.register(
        displayName: 'Alice',
        email: 'student@example.com',
        password: 'password123',
      ),
    ).thenThrow(const AuthFailure('This email is already used'));

    await expectLater(
      () => useCase(
        displayName: 'Alice',
        email: 'student@example.com',
        password: 'password123',
      ),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          'This email is already used',
        ),
      ),
    );
  });
}
