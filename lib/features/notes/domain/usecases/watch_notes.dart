import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';

/// Streams notes inside [subjectId] sorted by `updatedAt` descending (F2 AC6).
class WatchNotes {
  const WatchNotes(this._repository);

  final NotesRepository _repository;

  Stream<List<Note>> call(String subjectId) =>
      _repository.watchNotes(subjectId);
}
