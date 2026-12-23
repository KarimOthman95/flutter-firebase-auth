import 'package:flutter_application_1/features/notes/domain/entities/note.dart';

/// Contract for reading, creating, updating, and deleting notes (F2 + F3.1).
abstract interface class NotesRepository {
  /// Live stream of notes in [subjectId], ordered by `updatedAt` descending.
  Stream<List<Note>> watchNotes(String subjectId);

  /// Fetches a single note by [subjectId] and [noteId].
  Future<Note> getNote({required String subjectId, required String noteId});

  /// Creates a new note in [subjectId] and returns its generated ID.
  Future<String> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  /// Updates an existing note's title and content.
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  /// Deletes a note.
  Future<void> deleteNote({required String subjectId, required String noteId});

  /// Saves an AI-generated [summary] on the note and updates `summaryUpdatedAt`.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });
}
