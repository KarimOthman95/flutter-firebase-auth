import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/data/models/app_user_model.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';

/// Firebase Auth + Cloud Firestore implementation of [AuthRepository] (F1).
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._auth, this._firestore);

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUserModel.fromFirebaseUser(user).toEntity();
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        final data = doc.data();
        if (doc.exists && data != null) {
          return AppUserModel.fromMap(data, id: user.uid).toEntity();
        }
      } on FirebaseException {
        // Fall back to FirebaseAuth user profile when offline/unavailable.
      }
      return AppUserModel.fromFirebaseUser(user).toEntity();
    });
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    fb.UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException {
      throw const NetworkFailure('No connection. Try again.');
    }

    final user = credential.user;
    if (user == null) {
      throw const AuthFailure('Could not create account.');
    }

    await user.updateDisplayName(displayName);
    final model = AppUserModel(
      id: user.uid,
      email: email,
      displayName: displayName,
    );

    // Retry Firestore write once; if it still fails, sign out (F1 § 7).
    final userDoc = _firestore.collection('users').doc(user.uid);
    try {
      await userDoc.set(model.toCreateMap());
    } on FirebaseException {
      try {
        await userDoc.set(model.toCreateMap());
      } on FirebaseException {
        await _auth.signOut();
        throw const NetworkFailure('No connection. Try again.');
      }
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on fb.FirebaseAuthException catch (e) {
      // Never leak whether an account exists (F1 AC9).
      if (e.code == 'user-not-found' || e.code == 'invalid-email') {
        return;
      }
      throw _mapAuthException(e);
    } on FirebaseException {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Please sign in again.');
    }
    try {
      await _firestore.collection('users').doc(user.uid).update({
        'displayName': displayName,
      });
      await user.updateDisplayName(displayName);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException {
      throw const NetworkFailure('No connection. Try again.');
    }
  }

  Failure _mapAuthException(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return const AuthFailure('Wrong email or password');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Wait a moment.');
      case 'network-request-failed':
        return const NetworkFailure('No connection. Try again.');
      default:
        return AuthFailure(e.message ?? 'Authentication failed.');
    }
  }
}
