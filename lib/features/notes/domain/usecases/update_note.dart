import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';

/// Updates a note after validating title (1–80 chars) and content (<= 20 000) (F2 AC9).
class UpdateNote {
  const UpdateNote(this._repository);

  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || trimmedTitle.length > maxTitleLength) {
      throw const ValidationFailure(
        'Title must be between 1 and 80 characters.',
      );
    }
    if (content.length > maxContentLength) {
      throw const ValidationFailure('Content cannot exceed 20,000 characters.');
    }
    return _repository.updateNote(
      subjectId: subjectId,
      noteId: noteId,
      title: trimmedTitle,
      content: content,
    );
  }
}
