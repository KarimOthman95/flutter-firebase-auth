import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/data/models/note_model.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';

/// Firestore implementation of [NotesRepository] (F2 + F3).
class NotesRepositoryImpl implements NotesRepository {
  const NotesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notesCol(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('Please sign in to access your notes.');
    }
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    try {
      return _notesCol(subjectId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(
                  (doc) => NoteModel.fromMap(
                    doc.data(),
                    id: doc.id,
                    subjectId: subjectId,
                  ).toEntity(),
                )
                .toList(growable: false),
          )
          .handleError((Object error) {
            if (error is Failure) throw error;
            if (error is FirebaseException) {
              throw NetworkFailure(error.message ?? 'Could not load notes.');
            }
            throw const NetworkFailure('Could not load notes.');
          });
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not load notes.');
    }
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      final snapshot = await _notesCol(subjectId).doc(noteId).get();
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        throw const NotFoundFailure('This note was deleted.');
      }
      return NoteModel.fromMap(
        data,
        id: snapshot.id,
        subjectId: subjectId,
      ).toEntity();
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not load note.');
    }
  }

  @override
  Future<String> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    try {
      final docRef = _notesCol(subjectId).doc();
      await docRef.set({
        'title': title,
        'content': content,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not create note.');
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    try {
      await _notesCol(subjectId).doc(noteId).update({
        'title': title,
        'content': content,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not update note.');
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _notesCol(subjectId).doc(noteId).delete();
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not delete note.');
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    try {
      await _notesCol(subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      });
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not save summary.');
    }
  }
}
