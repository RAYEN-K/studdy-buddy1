/// Pure-Dart validation and normalization helpers for notes.
abstract final class NoteValidators {
  static const int minTitleLength = 1;
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  static String normalizeTitle(String value) => value.trim();

  static String? validateTitle(String? value) {
    final trimmed = normalizeTitle(value ?? '');
    if (trimmed.isEmpty) {
      return 'Title is required';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title must be at most $maxTitleLength characters';
    }
    return null;
  }

  static String? validateContent(String? value) {
    final content = value ?? '';
    if (content.length > maxContentLength) {
      return 'Content must be at most $maxContentLength characters';
    }
    return null;
  }
}
