import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

/// Cloud Firestore implementation of [NotesRepository].
class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  String _requireUid() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('You are not signed in.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _notesCollection(
    String uid,
    String subjectId,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      return Stream.error(const AuthFailure('You are not signed in.'));
    }

    return _notesCollection(uid, subjectId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    NoteModel.fromMap(doc.id, subjectId, doc.data()).toEntity(),
              )
              .toList(),
        )
        .handleError((Object error) {
          if (error is FirebaseException) {
            throw _mapFirebaseException(error);
          }
          throw error;
        });
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _requireUid();
    try {
      final doc = await _notesCollection(uid, subjectId).doc(noteId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromMap(doc.id, subjectId, data).toEntity();
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final uid = _requireUid();
    try {
      final model = NoteModel(
        id: '',
        subjectId: subjectId,
        title: title,
        content: content,
      );
      await _notesCollection(uid, subjectId).add(model.toCreateMap());
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final uid = _requireUid();
    try {
      final model = NoteModel(
        id: noteId,
        subjectId: subjectId,
        title: title,
        content: content,
      );
      await _notesCollection(
        uid,
        subjectId,
      ).doc(noteId).update(model.toUpdateMap());
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    final uid = _requireUid();
    try {
      await _notesCollection(uid, subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    final uid = _requireUid();
    try {
      await _notesCollection(uid, subjectId).doc(noteId).delete();
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'not-found' => const NotFoundFailure('This note was deleted'),
      'unavailable' || 'network-request-failed' => const NetworkFailure(
        'No connection. Try again.',
      ),
      'permission-denied' || 'unauthenticated' => const AuthFailure(
        'You do not have permission to access these notes.',
      ),
      _ => const NetworkFailure('Something went wrong. Try again.'),
    };
  }
}
