import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';

/// Fetches a single note by subject and note ID (used by StudyHub).
class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({required String subjectId, required String noteId}) {
    return _repository.getNote(subjectId: subjectId, noteId: noteId);
  }
}
