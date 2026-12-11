import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy_ai/features/auth/presentation/pages/login_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  late MockLoginCubit loginCubit;

  setUp(() async {
    await sl.reset();
    loginCubit = MockLoginCubit();
    when(() => loginCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<LoginCubit>(() => loginCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows progress indicator and disables button in loading state', (
    tester,
  ) async {
    when(() => loginCubit.state)
        .thenReturn(const LoginState(status: LoginStatus.loading));
    whenListen(
      loginCubit,
      const Stream<LoginState>.empty(),
      initialState: const LoginState(status: LoginStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows snackbar when state emits failure', (tester) async {
    when(() => loginCubit.state).thenReturn(const LoginState());
    whenListen(
      loginCubit,
      Stream.fromIterable(const [
        LoginState(status: LoginStatus.loading),
        LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ]),
      initialState: const LoginState(),
    );

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pump();

    expect(find.text('Wrong email or password'), findsOneWidget);
  });
}
