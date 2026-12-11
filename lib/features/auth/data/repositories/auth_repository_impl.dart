import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

/// FirebaseAuth + Cloud Firestore implementation of [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._firebaseAuth, this._firestore);

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  AppUser _mapFirebaseUser(User user, {Map<String, dynamic>? docData}) {
    if (docData != null) {
      final model = AppUserModel.fromMap(user.uid, docData);
      return AppUser(
        id: user.uid,
        email: model.email.isNotEmpty ? model.email : (user.email ?? ''),
        displayName: model.displayName.isNotEmpty
            ? model.displayName
            : (user.displayName ?? ''),
      );
    }

    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        return null;
      }
      try {
        final snapshot = await _userDoc(user.uid).get();
        return _mapFirebaseUser(user, docData: snapshot.data());
      } on FirebaseException {
        return _mapFirebaseUser(user);
      }
    });
  }

  @override
  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return null;
    }
    return _mapFirebaseUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Sign in failed. Try again.');
      }

      try {
        final snapshot = await _userDoc(user.uid).get();
        return _mapFirebaseUser(user, docData: snapshot.data());
      } on FirebaseException {
        return _mapFirebaseUser(user);
      }
    } on FirebaseAuthException catch (e) {
      throw _mapSignInException(e);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final User user;
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final created = credential.user;
      if (created == null) {
        throw const AuthFailure('Registration failed. Try again.');
      }
      user = created;
      await user.updateDisplayName(displayName);
    } on FirebaseAuthException catch (e) {
      throw _mapRegisterException(e);
    }

    final model = AppUserModel(
      id: user.uid,
      email: email,
      displayName: displayName,
    );
    await _writeProfileWithRetry(user, model);

    return model.toEntity();
  }

  Future<void> _writeProfileWithRetry(User user, AppUserModel model) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await _userDoc(user.uid).set(model.toMap());
        return;
      } on FirebaseException catch (e) {
        if (attempt == 1) {
          await _safeSignOut();
          throw _mapFirestoreException(e);
        }
      } catch (_) {
        if (attempt == 1) {
          await _safeSignOut();
          throw const AuthFailure(
            'Could not finish creating your profile. Try again.',
          );
        }
      }
    }
  }

  Future<void> _safeSignOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (_) {
      // Best-effort cleanup so no half-created session remains active.
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapCommonAuthException(
        e,
        fallback: 'Could not sign out. Try again.',
      );
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        // Never leak whether an account exists for the entered email.
        return;
      }
      throw _mapCommonAuthException(
        e,
        fallback: 'Could not send reset email. Try again.',
      );
    }
  }

  @override
  Future<AppUser> updateDisplayName({required String displayName}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure('You are not signed in.');
    }

    try {
      await _userDoc(user.uid).set({
        'displayName': displayName,
        'email': user.email ?? '',
      }, SetOptions(merge: true));
      await user.updateDisplayName(displayName);
      return AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapCommonAuthException(
        e,
        fallback: 'Could not update display name. Try again.',
      );
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  Failure _mapSignInException(FirebaseAuthException e) {
    return switch (e.code) {
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'invalid-email' => const AuthFailure('Wrong email or password'),
      'user-disabled' => const AuthFailure('This account has been disabled.'),
      _ => _mapCommonAuthException(e, fallback: 'Sign in failed. Try again.'),
    };
  }

  Failure _mapRegisterException(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => const AuthFailure('This email is already used'),
      'invalid-email' => const ValidationFailure('Enter a valid email address'),
      'weak-password' => const ValidationFailure('Password is too weak'),
      _ => _mapCommonAuthException(
        e,
        fallback: 'Registration failed. Try again.',
      ),
    };
  }

  Failure _mapCommonAuthException(
    FirebaseAuthException e, {
    required String fallback,
  }) {
    return switch (e.code) {
      'network-request-failed' => const NetworkFailure(
        'No connection. Try again.',
      ),
      'too-many-requests' => const AuthFailure(
        'Too many attempts. Wait a moment.',
      ),
      'invalid-email' => const ValidationFailure('Enter a valid email address'),
      _ => AuthFailure(fallback),
    };
  }

  Failure _mapFirestoreException(FirebaseException e) {
    return switch (e.code) {
      'unavailable' || 'network-request-failed' => const NetworkFailure(
        'No connection. Try again.',
      ),
      _ => const AuthFailure('Something went wrong. Try again.'),
    };
  }
}
