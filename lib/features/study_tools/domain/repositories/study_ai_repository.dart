import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';

/// Contract for AI-powered study tools (F3).
abstract interface class StudyAiRepository {
  /// Generates a 3–6 bullet point summary in the note's language.
  Future<String> summarize(Note note);

  /// Generates a 5-question multiple-choice quiz from [note].
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Generates an 8-card flashcard deck from [note].
  Future<List<Flashcard>> generateFlashcards(Note note);
}
