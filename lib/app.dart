import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';

/// Root widget of the StudyBuddy application.
class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key, this.router});

  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyBuddy',
      theme: AppTheme.light,
      routerConfig: router ?? sl<GoRouter>(),
    );
  }
}
