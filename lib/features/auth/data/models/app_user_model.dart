import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';

/// Firestore representation of a user profile document at `users/{uid}`.
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;
  final DateTime? createdAt;

  factory AppUserModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    final DateTime? createdAt = switch (rawCreatedAt) {
      Timestamp ts => ts.toDate(),
      DateTime dt => dt,
      _ => null,
    };

    return AppUserModel(
      id: id,
      email: (map['email'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
      createdAt: createdAt,
    );
  }

  /// Map used when creating `users/{uid}` in Firestore.
  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser toEntity() {
    return AppUser(id: id, email: email, displayName: displayName);
  }
}
