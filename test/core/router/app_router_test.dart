import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/app.dart';
import 'package:studybuddy_ai/core/di/injection.dart';
import 'package:studybuddy_ai/core/router/app_router.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy_ai/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy_ai/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy_ai/features/subjects/presentation/cubit/subjects_state.dart';

class MockWatchAuthState extends Mock implements WatchAuthState {}

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late StreamController<AppUser?> authController;
  late MockWatchAuthState watchAuthState;
  late MockGetCurrentUser getCurrentUser;
  late MockLoginCubit loginCubit;
  late MockSubjectsCubit subjectsCubit;

  const user = AppUser(
    id: 'uid-1',
    email: 'student@example.com',
    displayName: 'Alice',
  );

  setUp(() async {
    await sl.reset();
    authController = StreamController<AppUser?>.broadcast();
    watchAuthState = MockWatchAuthState();
    getCurrentUser = MockGetCurrentUser();
    loginCubit = MockLoginCubit();
    subjectsCubit = MockSubjectsCubit();

    when(() => watchAuthState()).thenAnswer((_) => authController.stream);
    when(() => loginCubit.state).thenReturn(const LoginState());
    when(() => loginCubit.close()).thenAnswer((_) async {});
    whenListen(
      loginCubit,
      const Stream<LoginState>.empty(),
      initialState: const LoginState(),
    );

    when(() => subjectsCubit.state).thenReturn(const SubjectsState());
    when(() => subjectsCubit.watch()).thenReturn(null);
    when(() => subjectsCubit.close()).thenAnswer((_) async {});
    whenListen(
      subjectsCubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(),
    );

    sl.registerFactory<LoginCubit>(() => loginCubit);
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);
  });

  tearDown(() async {
    await authController.close();
    await sl.reset();
  });

  testWidgets('signed-out user opening /subjects is redirected to /login', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(null);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
    );

    await tester.pumpWidget(StudyBuddyApp(router: router));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
  });

  testWidgets('signed-in user opens directly on /subjects without /login', (
    tester,
  ) async {
    when(() => getCurrentUser()).thenReturn(user);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
    );

    await tester.pumpWidget(StudyBuddyApp(router: router));
    await tester.pump();
    await tester.pump();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.subjects);
  });

  testWidgets('signing out redirects user back to /login', (tester) async {
    when(() => getCurrentUser()).thenReturn(user);
    final router = createAppRouter(
      watchAuthState: watchAuthState,
      getCurrentUser: getCurrentUser,
    );

    await tester.pumpWidget(StudyBuddyApp(router: router));
    await tester.pump();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.subjects);

    authController.add(null);
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
  });
}
