import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studybuddy_ai/app.dart';

void main() {
  testWidgets('StudyBuddyApp renders injected router', (
    WidgetTester tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('StudyBuddy')),
        ),
      ],
    );

    await tester.pumpWidget(StudyBuddyApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('StudyBuddy'), findsOneWidget);
  });
}
