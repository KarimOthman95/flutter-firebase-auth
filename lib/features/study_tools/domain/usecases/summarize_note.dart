import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates an AI summary for a note and persists it on the note (F3.1).
class SummarizeNote {
  const SummarizeNote(this._aiRepository, this._notesRepository);

  static const int minNoteLength = 200;

  final StudyAiRepository _aiRepository;
  final NotesRepository _notesRepository;

  Future<String> call(Note note) async {
    if (note.content.trim().length < minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    final summary = await _aiRepository.summarize(note);
    await _notesRepository.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
