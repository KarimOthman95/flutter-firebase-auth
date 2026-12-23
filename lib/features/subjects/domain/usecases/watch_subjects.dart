import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';

/// Streams the current user's subjects ordered by creation date (F2 AC3).
class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
