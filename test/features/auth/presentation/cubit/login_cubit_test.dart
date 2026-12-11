import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_state.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signInUseCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );

  setUp(() {
    signInUseCase = MockSignIn();
  });

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when SignIn succeeds',
    build: () {
      when(
        () => signInUseCase(
          email: 'student@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => user);
      return LoginCubit(signInUseCase);
    },
    act: (cubit) =>
        cubit.signIn(email: 'student@example.com', password: 'password123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success, user: user),
    ],
    verify: (_) {
      verify(
        () => signInUseCase(
          email: 'student@example.com',
          password: 'password123',
        ),
      ).called(1);
    },
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] when SignIn throws AuthFailure',
    build: () {
      when(() => signInUseCase(email: 'student@example.com', password: 'wrong'))
          .thenThrow(const AuthFailure('Wrong email or password'));
      return LoginCubit(signInUseCase);
    },
    act: (cubit) =>
        cubit.signIn(email: 'student@example.com', password: 'wrong'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );
}
