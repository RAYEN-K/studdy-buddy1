/// Pure-Dart validation and normalization helpers for subjects.
abstract final class SubjectValidators {
  static const int minNameLength = 1;
  static const int maxNameLength = 40;

  static String normalizeName(String value) => value.trim();

  static String? validateName(String? value) {
    final trimmed = normalizeName(value ?? '');
    if (trimmed.isEmpty) {
      return 'Subject name is required';
    }
    if (trimmed.length > maxNameLength) {
      return 'Subject name must be at most $maxNameLength characters';
    }
    return null;
  }
}
