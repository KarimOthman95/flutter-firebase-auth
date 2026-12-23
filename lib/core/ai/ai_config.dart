/// Gemini model configuration for Firebase AI Logic (docs/architecture.md § 2).
///
/// The model name lives ONLY here (AGENTS.md § 6): never hardcode a model
/// name anywhere else in the app.
abstract final class AiConfig {
  /// Primary Gemini Flash model from Firebase AI Logic models documentation.
  static const String model = 'gemini-3.8-flash';

  /// Minimum note content length required to run AI study tools (F3 AC2).
  static const int minNoteLength = 200;

  /// Maximum note content accepted for AI calls
  /// (matches the Firestore data model: content is 0–20 000 chars).
  static const int maxNoteChars = 20000;

  /// Questions in an AI-generated quiz (F3.2).
  static const int quizQuestionCount = 5;

  /// Cards in an AI-generated flashcard deck (F3.3).
  static const int flashcardCount = 8;
}
