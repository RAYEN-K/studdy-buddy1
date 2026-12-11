import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy_ai/features/notes/data/models/note_model.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';

void main() {
  group('NoteModel', () {
    test('fromMap and toEntity map Firestore fields to Note', () {
      final updatedAt = DateTime(2026, 12, 8, 12, 30);
      final model = NoteModel.fromMap('note-1', 'sub-1', {
        'title': 'OSI Model',
        'content': 'Physical, Data Link, Network...',
        'summary': 'Short summary',
        'updatedAt': Timestamp.fromDate(updatedAt),
      });

      expect(
        model.toEntity(),
        Note(
          id: 'note-1',
          subjectId: 'sub-1',
          title: 'OSI Model',
          content: 'Physical, Data Link, Network...',
          summary: 'Short summary',
          updatedAt: updatedAt,
        ),
      );
    });

    test('toCreateMap and toUpdateMap set serverTimestamp fields', () {
      const model = NoteModel(
        id: 'note-1',
        subjectId: 'sub-1',
        title: 'OSI Model',
        content: 'Body',
      );

      final createMap = model.toCreateMap();
      expect(createMap['title'], 'OSI Model');
      expect(createMap['content'], 'Body');
      expect(createMap['createdAt'], isA<FieldValue>());
      expect(createMap['updatedAt'], isA<FieldValue>());

      final updateMap = model.toUpdateMap();
      expect(updateMap['title'], 'OSI Model');
      expect(updateMap['content'], 'Body');
      expect(updateMap.containsKey('createdAt'), isFalse);
      expect(updateMap['updatedAt'], isA<FieldValue>());
    });
  });
}
