import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/forgot_password_state.dart';

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() {
    sendPasswordReset = MockSendPasswordReset();
  });

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, sent] when SendPasswordReset succeeds',
    build: () {
      when(() => sendPasswordReset(email: 'student@example.com'))
          .thenAnswer((_) async {});
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendReset(email: 'student@example.com'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(status: ForgotPasswordStatus.sent),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when SendPasswordReset throws NetworkFailure',
    build: () {
      when(() => sendPasswordReset(email: 'student@example.com'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ForgotPasswordCubit(sendPasswordReset);
    },
    act: (cubit) => cubit.sendReset(email: 'student@example.com'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
