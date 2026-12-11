import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/subject_notes_page.dart';
import '../../features/study_tools/presentation/pages/study_hub_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';

/// Route paths defined in `docs/product/features.md`.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String subjectNotes = '/subjects/:subjectId';
  static const String newNote = '/subjects/:subjectId/notes/new';
  static const String noteEditor = '/subjects/:subjectId/notes/:noteId';
  static const String studyHub = '/subjects/:subjectId/notes/:noteId/study';
  static const String profile = '/profile';
}

/// Bridges [WatchAuthState] stream updates into [GoRouter.refreshListenable].
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable({
    required WatchAuthState watchAuthState,
    required GetCurrentUser getCurrentUser,
  }) : _currentUser = getCurrentUser() {
    _subscription = watchAuthState().listen((user) {
      if (user != _currentUser) {
        _currentUser = user;
        notifyListeners();
      }
    });
  }

  AppUser? _currentUser;
  late final StreamSubscription<AppUser?> _subscription;

  bool get isSignedIn => _currentUser != null;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

const Set<String> _publicRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

/// Creates the application [GoRouter] with auth redirect protection.
GoRouter createAppRouter({
  required WatchAuthState watchAuthState,
  required GetCurrentUser getCurrentUser,
  String initialLocation = AppRoutes.subjects,
}) {
  final refreshListenable = AuthRefreshListenable(
    watchAuthState: watchAuthState,
    getCurrentUser: getCurrentUser,
  );

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isPublic = _publicRoutes.contains(location);

      if (!refreshListenable.isSignedIn) {
        return isPublic ? null : AppRoutes.login;
      }

      if (isPublic) {
        return AppRoutes.subjects;
      }

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (_, _) => const SubjectsPage(),
      ),
      GoRoute(
        path: AppRoutes.subjectNotes,
        builder: (_, state) {
          final subjectId = state.pathParameters['subjectId'] ?? '';
          final subjectName = state.extra is String
              ? state.extra! as String
              : 'Notes';
          return SubjectNotesPage(
            subjectId: subjectId,
            subjectName: subjectName,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.newNote,
        builder: (_, state) =>
            NoteEditorPage(subjectId: state.pathParameters['subjectId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.noteEditor,
        builder: (_, state) => NoteEditorPage(
          subjectId: state.pathParameters['subjectId'] ?? '',
          noteId: state.pathParameters['noteId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.studyHub,
        builder: (_, state) => StudyHubPage(
          subjectId: state.pathParameters['subjectId'] ?? '',
          noteId: state.pathParameters['noteId'] ?? '',
        ),
      ),
      GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage()),
    ],
  );
}
