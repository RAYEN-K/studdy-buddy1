import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/auth/data/models/app_user_model.dart';
import 'package:studybuddy_ai/features/auth/domain/entities/app_user.dart';

void main() {
  group('AppUserModel', () {
    test('fromMap and toEntity map Firestore fields to AppUser', () {
      final createdAt = DateTime(2026, 12, 8);
      final model = AppUserModel.fromMap('uid-1', {
        'email': 'student@example.com',
        'displayName': 'Alice',
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(model.id, 'uid-1');
      expect(model.email, 'student@example.com');
      expect(model.displayName, 'Alice');
      expect(model.createdAt, createdAt);
      expect(
        model.toEntity(),
        const AppUser(
          id: 'uid-1',
          email: 'student@example.com',
          displayName: 'Alice',
        ),
      );
    });

    test('toMap includes displayName, email, and serverTimestamp', () {
      const model = AppUserModel(
        id: 'uid-1',
        email: 'student@example.com',
        displayName: 'Alice',
      );

      final map = model.toMap();

      expect(map['displayName'], 'Alice');
      expect(map['email'], 'student@example.com');
      expect(map['createdAt'], isA<FieldValue>());
    });
  });
}
