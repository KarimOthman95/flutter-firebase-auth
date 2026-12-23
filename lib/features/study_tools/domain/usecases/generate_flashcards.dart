import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates an 8-card flashcard deck from a note (F3.3).
class GenerateFlashcards {
  const GenerateFlashcards(this._aiRepository);

  static const int minNoteLength = 200;

  final StudyAiRepository _aiRepository;

  Future<List<Flashcard>> call(Note note) {
    if (note.content.trim().length < minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    return _aiRepository.generateFlashcards(note);
  }
}
