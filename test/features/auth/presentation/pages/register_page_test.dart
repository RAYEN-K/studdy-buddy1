import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy_ai/features/auth/presentation/pages/register_page.dart';

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

void main() {
  late MockRegisterCubit registerCubit;

  setUp(() async {
    await sl.reset();
    registerCubit = MockRegisterCubit();
    when(() => registerCubit.close()).thenAnswer((_) async {});
    sl.registerFactory<RegisterCubit>(() => registerCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows field errors without calling cubit on invalid input', (
    tester,
  ) async {
    when(() => registerCubit.state).thenReturn(const RegisterState());
    whenListen(
      registerCubit,
      const Stream<RegisterState>.empty(),
      initialState: const RegisterState(),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));
    final submitButton = find.byType(FilledButton);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Display name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    verifyNever(
      () => registerCubit.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('shows progress indicator in loading state', (tester) async {
    when(() => registerCubit.state)
        .thenReturn(const RegisterState(status: RegisterStatus.loading));
    whenListen(
      registerCubit,
      const Stream<RegisterState>.empty(),
      initialState: const RegisterState(status: RegisterStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
