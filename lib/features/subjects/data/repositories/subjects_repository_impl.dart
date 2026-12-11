import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

/// Cloud Firestore implementation of [SubjectsRepository].
class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._firebaseAuth, this._firestore);

  static const int _batchLimit = 500;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  String _requireUid() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('You are not signed in.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _subjectsCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  CollectionReference<Map<String, dynamic>> _notesCollection(
    String uid,
    String subjectId,
  ) {
    return _subjectsCollection(uid).doc(subjectId).collection('notes');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      return Stream.error(const AuthFailure('You are not signed in.'));
    }

    return _subjectsCollection(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SubjectModel.fromMap(doc.id, doc.data()).toEntity())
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
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    final uid = _requireUid();
    try {
      final model = SubjectModel(id: '', name: name, colorValue: colorValue);
      await _subjectsCollection(uid).add(model.toCreateMap());
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    final uid = _requireUid();
    try {
      await _subjectsCollection(uid).doc(subjectId).update({'name': name});
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<int> countSubjectNotes(String subjectId) async {
    final uid = _requireUid();
    try {
      final snapshot = await _notesCollection(uid, subjectId).count().get();
      return snapshot.count ?? 0;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    final uid = _requireUid();
    try {
      while (true) {
        final notesSnapshot = await _notesCollection(
          uid,
          subjectId,
        ).limit(_batchLimit).get();
        if (notesSnapshot.docs.isEmpty) {
          break;
        }

        final batch = _firestore.batch();
        for (final doc in notesSnapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();

        if (notesSnapshot.docs.length < _batchLimit) {
          break;
        }
      }

      await _subjectsCollection(uid).doc(subjectId).delete();
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    return switch (e.code) {
      'not-found' => const NotFoundFailure('This subject was deleted'),
      'unavailable' || 'network-request-failed' => const NetworkFailure(
        'No connection. Try again.',
      ),
      'permission-denied' || 'unauthenticated' => const AuthFailure(
        'You do not have permission to access these subjects.',
      ),
      _ => const NetworkFailure('Something went wrong. Try again.'),
    };
  }
}
