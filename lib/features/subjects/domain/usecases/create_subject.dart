import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';

/// Creates a subject after validating its name (1–40 chars, trimmed) (F2 AC2).
class CreateSubject {
  const CreateSubject(this._repository);

  static const int maxNameLength = 40;

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > maxNameLength) {
      throw const ValidationFailure(
        'Subject name must be between 1 and 40 characters.',
      );
    }
    return _repository.createSubject(name: trimmed, colorValue: colorValue);
  }
}
