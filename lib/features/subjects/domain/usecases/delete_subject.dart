import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';

/// Deletes a subject and all of its notes (F2 AC5).
class DeleteSubject {
  const DeleteSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call(String subjectId) => _repository.deleteSubject(subjectId);
}
