/// Pure Dart validation helpers for authentication and profile forms (F1).
abstract final class AuthValidators {
  static const int minNameLength = 2;
  static const int maxNameLength = 40;
  static const int minPasswordLength = 8;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Validates a display name (2–40 trimmed chars). Returns `null` if valid.
  static String? validateDisplayName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.length < minNameLength || trimmed.length > maxNameLength) {
      return 'Name must be 2 to 40 characters.';
    }
    return null;
  }

  /// Validates an email address (trimmed). Returns `null` if valid.
  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty || !_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  /// Validates a password (at least 8 characters). Returns `null` if valid.
  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.length < minPasswordLength) {
      return 'Password must be at least 8 characters.';
    }
    return null;
  }

  /// Validates that [confirm] matches [password]. Returns `null` if valid.
  static String? validateConfirmPassword(String? password, String? confirm) {
    if ((confirm ?? '').isEmpty || confirm != password) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Normalizes an email address for Firebase Auth (trimmed + lowercased).
  static String normalizeEmail(String email) => email.trim().toLowerCase();
}
