import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy_ai/features/auth/presentation/pages/profile_page.dart';

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  late MockProfileCubit profileCubit;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );

  setUp(() async {
    await sl.reset();
    profileCubit = MockProfileCubit();
    when(() => profileCubit.close()).thenAnswer((_) async {});
    when(() => profileCubit.loadProfile()).thenReturn(null);
    sl.registerFactory<ProfileCubit>(() => profileCubit);
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders loading indicator when loading', (tester) async {
    when(() => profileCubit.state)
        .thenReturn(const ProfileState(status: ProfileStatus.loading));
    whenListen(
      profileCubit,
      const Stream<ProfileState>.empty(),
      initialState: const ProfileState(status: ProfileStatus.loading),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renders error state with Retry button when load fails', (
    tester,
  ) async {
    when(() => profileCubit.state).thenReturn(
      const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'Failed to load',
      ),
    );
    whenListen(
      profileCubit,
      const Stream<ProfileState>.empty(),
      initialState: const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'Failed to load',
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('Failed to load'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('renders user name, email, Save and Sign out when loaded', (
    tester,
  ) async {
    when(
      () => profileCubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.loaded, user: user));
    whenListen(
      profileCubit,
      const Stream<ProfileState>.empty(),
      initialState: const ProfileState(
        status: ProfileStatus.loaded,
        user: user,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('A'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('student@example.com'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });
}
