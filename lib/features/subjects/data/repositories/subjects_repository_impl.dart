import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/data/models/subject_model.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';

/// Firestore implementation of [SubjectsRepository] (F2).
class SubjectsRepositoryImpl implements SubjectsRepository {
  const SubjectsRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _subjectsCol() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthFailure('Please sign in to access your subjects.');
    }
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    try {
      return _subjectsCol()
          .orderBy('createdAt', descending: false)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(
                  (doc) =>
                      SubjectModel.fromMap(doc.data(), id: doc.id).toEntity(),
                )
                .toList(growable: false),
          )
          .handleError((Object error) {
            if (error is Failure) throw error;
            if (error is FirebaseException) {
              throw NetworkFailure(error.message ?? 'Could not load subjects.');
            }
            throw const NetworkFailure('Could not load subjects.');
          });
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not load subjects.');
    }
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      await _subjectsCol().add({
        'name': name,
        'colorValue': colorValue,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not create subject.');
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _subjectsCol().doc(subjectId).update({'name': name});
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not rename subject.');
    }
  }

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      final snapshot = await _subjectsCol()
          .doc(subjectId)
          .collection('notes')
          .get();
      return snapshot.size;
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not count notes.');
    }
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    try {
      final subjectRef = _subjectsCol().doc(subjectId);
      final notesCol = subjectRef.collection('notes');

      // Delete notes in batches of up to 500 (F2 § 7).
      while (true) {
        final snapshot = await notesCol.limit(500).get();
        if (snapshot.docs.isEmpty) break;
        final batch = _firestore.batch();
        for (final doc in snapshot.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      await subjectRef.delete();
    } on Failure {
      rethrow;
    } on FirebaseException catch (e) {
      throw NetworkFailure(e.message ?? 'Could not delete subject.');
    }
  }
}
