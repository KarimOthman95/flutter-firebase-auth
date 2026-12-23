import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';

/// Counts the notes inside a subject for delete confirmation (F2 AC5).
class CountSubjectNotes {
  const CountSubjectNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) => _repository.countNotes(subjectId);
}
