import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';

/// Deletes a note from a subject (F2 AC13).
class DeleteNote {
  const DeleteNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({required String subjectId, required String noteId}) {
    return _repository.deleteNote(subjectId: subjectId, noteId: noteId);
  }
}
