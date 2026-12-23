import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';

/// Contract for authentication and profile operations (F1).
abstract interface class AuthRepository {
  /// Emits the signed-in [AppUser] or `null` when signed out.
  Stream<AppUser?> authStateChanges();

  /// Returns the currently signed-in [AppUser], or `null` if signed out.
  AppUser? get currentUser;

  /// Signs in with trimmed, lowercased [email] and [password].
  Future<void> signIn({required String email, required String password});

  /// Creates an account and writes `users/{uid}` in Firestore.
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password reset email if an account exists.
  Future<void> sendPasswordReset(String email);

  /// Updates the current user's display name in Auth and Firestore.
  Future<void> updateDisplayName(String displayName);
}
