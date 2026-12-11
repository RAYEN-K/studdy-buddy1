/// Pure-Dart validation and normalization helpers for authentication fields.
abstract final class AuthValidators {
  static const int minNameLength = 2;
  static const int maxNameLength = 40;
  static const int minPasswordLength = 8;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String normalizeDisplayName(String value) => value.trim();

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String? validateDisplayName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Display name is required';
    }
    if (trimmed.length < minNameLength || trimmed.length > maxNameLength) {
      return 'Display name must be $minNameLength–$maxNameLength characters';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final normalized = normalizeEmail(value ?? '');
    if (normalized.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(normalized)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  static String? validateSignInPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final confirmation = value ?? '';
    if (confirmation.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirmation != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}
