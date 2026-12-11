import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';

/// Firestore representation of `users/{uid}/subjects/{subjectId}`.
class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime? createdAt;

  factory SubjectModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    final DateTime? createdAt = switch (rawCreatedAt) {
      Timestamp ts => ts.toDate(),
      DateTime dt => dt,
      _ => null,
    };

    return SubjectModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      colorValue: (map['colorValue'] as int?) ?? 0xFF4F46E5,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'name': name,
      'colorValue': colorValue,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  Subject toEntity() {
    return Subject(
      id: id,
      name: name,
      colorValue: colorValue,
      createdAt: createdAt,
    );
  }
}
