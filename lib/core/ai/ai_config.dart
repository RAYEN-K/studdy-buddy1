/// Configuration for Firebase AI Logic (Gemini).
abstract final class AiConfig {
  /// Active Gemini model ID from Firebase AI Logic (`firebase.google.com/docs/ai-logic/models`).
  static const String model = 'gemini-3.5-flash-lite';

  static const int minNoteLength = 200;
  static const int quizSize = 5;
  static const int flashcardCount = 8;
}
