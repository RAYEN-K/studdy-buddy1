import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/register.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/register_state.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister registerUseCase;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );

  setUp(() {
    registerUseCase = MockRegister();
  });

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when Register succeeds',
    build: () {
      when(
        () => registerUseCase(
          displayName: 'Alice',
          email: 'student@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => user);
      return RegisterCubit(registerUseCase);
    },
    act: (cubit) => cubit.register(
      displayName: 'Alice',
      email: 'student@example.com',
      password: 'password123',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success, user: user),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when Register throws AuthFailure',
    build: () {
      when(
        () => registerUseCase(
          displayName: 'Alice',
          email: 'student@example.com',
          password: 'password123',
        ),
      ).thenThrow(const AuthFailure('This email is already used'));
      return RegisterCubit(registerUseCase);
    },
    act: (cubit) => cubit.register(
      displayName: 'Alice',
      email: 'student@example.com',
      password: 'password123',
    ),
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );
}
