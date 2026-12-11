import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/sign_in.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Student',
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  test('trims and lowercases email and returns AppUser on success', () async {
    when(
      () => repository.signIn(
        email: 'student@example.com',
        password: 'password123',
      ),
    ).thenAnswer((_) async => user);

    final result = await useCase(
      email: '  Student@Example.com ',
      password: 'password123',
    );

    expect(result, user);
    verify(
      () => repository.signIn(
        email: 'student@example.com',
        password: 'password123',
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure without calling repository when invalid',
    () async {
      await expectLater(
        () => useCase(email: 'invalid-email', password: ''),
        throwsA(isA<ValidationFailure>()),
      );

      verifyZeroInteractions(repository);
    },
  );

  test('propagates AuthFailure when repository throws', () async {
    when(
      () => repository.signIn(
        email: 'student@example.com',
        password: 'wrong-password',
      ),
    ).thenThrow(const AuthFailure('Wrong email or password'));

    await expectLater(
      () => useCase(email: 'student@example.com', password: 'wrong-password'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.message,
          'message',
          'Wrong email or password',
        ),
      ),
    );
  });
}
