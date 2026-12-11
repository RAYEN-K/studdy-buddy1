import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy_ai/features/auth/presentation/pages/forgot_password_page.dart';

class MockForgotPasswordCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

void main() {
  late MockForgotPasswordCubit forgotPasswordCubit;

  setUp(() async {
    await sl.reset();
    forgotPasswordCubit = MockForgotPasswordCubit();
    when(() => forgotPasswordCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<ForgotPasswordCubit>(() => forgotPasswordCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows progress indicator in loading state', (tester) async {
    when(() => forgotPasswordCubit.state).thenReturn(
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
    );
    whenListen(
      forgotPasswordCubit,
      const Stream<ForgotPasswordState>.empty(),
      initialState: const ForgotPasswordState(
        status: ForgotPasswordStatus.loading,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows confirmation message when reset link is sent', (
    tester,
  ) async {
    when(
      () => forgotPasswordCubit.state,
    ).thenReturn(const ForgotPasswordState(status: ForgotPasswordStatus.sent));
    whenListen(
      forgotPasswordCubit,
      const Stream<ForgotPasswordState>.empty(),
      initialState: const ForgotPasswordState(
        status: ForgotPasswordStatus.sent,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordPage()));

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });
}
