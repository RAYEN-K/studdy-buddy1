import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/subjects/data/models/subject_model.dart';
import 'package:studybuddy_ai/features/subjects/domain/entities/subject.dart';

void main() {
  group('SubjectModel', () {
    test('fromMap and toEntity map Firestore fields to Subject', () {
      final createdAt = DateTime(2026, 12, 8);
      final model = SubjectModel.fromMap('sub-1', {
        'name': 'Networks',
        'colorValue': 0xFF4F46E5,
        'createdAt': Timestamp.fromDate(createdAt),
      });

      expect(
        model.toEntity(),
        Subject(
          id: 'sub-1',
          name: 'Networks',
          colorValue: 0xFF4F46E5,
          createdAt: createdAt,
        ),
      );
    });

    test('toCreateMap sets serverTimestamp for createdAt', () {
      const model = SubjectModel(
        id: '',
        name: 'Algebra',
        colorValue: 0xFF10B981,
      );

      final map = model.toCreateMap();

      expect(map['name'], 'Algebra');
      expect(map['colorValue'], 0xFF10B981);
      expect(map['createdAt'], isA<FieldValue>());
    });
  });
}
