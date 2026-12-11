import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/profile_state.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockGetCurrentUser getCurrentUser;
  late MockUpdateDisplayName updateDisplayName;
  late MockSignOut signOut;

  const initialUser = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );
  const updatedUser = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Bob',
  );

  setUp(() {
    getCurrentUser = MockGetCurrentUser();
    updateDisplayName = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  blocTest<ProfileCubit, ProfileState>(
    'loadProfile emits [loading, loaded] with current user',
    build: () {
      when(() => getCurrentUser()).thenReturn(initialUser);
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    act: (cubit) => cubit.loadProfile(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.loaded, user: initialUser),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'loadProfile emits [loading, failure] when GetCurrentUser throws',
    build: () {
      when(() => getCurrentUser()).thenThrow(const AuthFailure('Load error'));
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    act: (cubit) => cubit.loadProfile(),
    expect: () => const [
      ProfileState(status: ProfileStatus.loading),
      ProfileState(status: ProfileStatus.failure, errorMessage: 'Load error'),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'saveDisplayName emits [saving, saved] when UpdateDisplayName succeeds',
    build: () {
      when(() => updateDisplayName(displayName: 'Bob'))
          .thenAnswer((_) async => updatedUser);
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    seed: () =>
        const ProfileState(status: ProfileStatus.loaded, user: initialUser),
    act: (cubit) => cubit.saveDisplayName('Bob'),
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: initialUser),
      ProfileState(status: ProfileStatus.saved, user: updatedUser),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'saveDisplayName emits [saving, failure] when UpdateDisplayName fails',
    build: () {
      when(() => updateDisplayName(displayName: 'Bob'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    seed: () =>
        const ProfileState(status: ProfileStatus.loaded, user: initialUser),
    act: (cubit) => cubit.saveDisplayName('Bob'),
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: initialUser),
      ProfileState(
        status: ProfileStatus.failure,
        user: initialUser,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits [saving, signedOut] when SignOut succeeds',
    build: () {
      when(() => signOut()).thenAnswer((_) async {});
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    seed: () =>
        const ProfileState(status: ProfileStatus.loaded, user: initialUser),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: initialUser),
      ProfileState(status: ProfileStatus.signedOut),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut emits [saving, failure] when SignOut throws',
    build: () {
      when(() => signOut())
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return ProfileCubit(getCurrentUser, updateDisplayName, signOut);
    },
    seed: () =>
        const ProfileState(status: ProfileStatus.loaded, user: initialUser),
    act: (cubit) => cubit.signOut(),
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: initialUser),
      ProfileState(
        status: ProfileStatus.failure,
        user: initialUser,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
