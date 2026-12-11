import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

/// Firestore representation of `users/{uid}/subjects/{subjectId}/notes/{noteId}`.
class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime? updatedAt;

  factory NoteModel.fromMap(
    String id,
    String subjectId,
    Map<String, dynamic> map,
  ) {
    final DateTime? updatedAt = _parseDateTime(map['updatedAt']);
    final DateTime? summaryUpdatedAt = _parseDateTime(map['summaryUpdatedAt']);

    return NoteModel(
      id: id,
      subjectId: subjectId,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      summary: map['summary'] as String?,
      summaryUpdatedAt: summaryUpdatedAt,
      updatedAt: updatedAt,
    );
  }

  static DateTime? _parseDateTime(Object? raw) {
    return switch (raw) {
      Timestamp ts => ts.toDate(),
      DateTime dt => dt,
      _ => null,
    };
  }

  Map<String, dynamic> toCreateMap() {
    return {
      'title': title,
      'content': content,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Note toEntity() {
    return Note(
      id: id,
      subjectId: subjectId,
      title: title,
      content: content,
      summary: summary,
      summaryUpdatedAt: summaryUpdatedAt,
      updatedAt: updatedAt,
    );
  }
}
