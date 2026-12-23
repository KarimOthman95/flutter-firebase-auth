import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';

/// Contract for managing the user's subjects (F2).
abstract interface class SubjectsRepository {
  /// Live stream of subjects ordered by `createdAt` ascending.
  Stream<List<Subject>> watchSubjects();

  /// Creates a subject with [name] (1–40 chars) and ARGB [colorValue].
  Future<void> createSubject({required String name, required int colorValue});

  /// Renames an existing subject.
  Future<void> renameSubject({required String subjectId, required String name});

  /// Returns the number of notes inside [subjectId] (used for delete confirmation).
  Future<int> countNotes(String subjectId);

  /// Deletes [subjectId] and all its notes in batches.
  Future<void> deleteSubject(String subjectId);
}
