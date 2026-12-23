import 'dart:async';

import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages the live list and CRUD actions for subjects (F2).
class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._countSubjectNotes,
    this._deleteSubject,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final CountSubjectNotes _countSubjectNotes;
  final DeleteSubject _deleteSubject;

  StreamSubscription<List<Subject>>? _subscription;

  void start() {
    emit(state.copyWith(status: SubjectsStatus.loading, clearError: true));
    _subscription?.cancel();
    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) return;
        emit(SubjectsState(status: SubjectsStatus.success, subjects: subjects));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Could not load subjects.';
        emit(
          state.copyWith(status: SubjectsStatus.failure, errorMessage: message),
        );
      },
    );
  }

  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      await _createSubject(name: name, colorValue: colorValue);
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: SubjectsStatus.failure, errorMessage: f.message),
      );
    }
  }

  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _renameSubject(subjectId: subjectId, name: name);
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: SubjectsStatus.failure, errorMessage: f.message),
      );
    }
  }

  Future<int> countNotes(String subjectId) => _countSubjectNotes(subjectId);

  Future<void> deleteSubject(String subjectId) async {
    try {
      await _deleteSubject(subjectId);
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: SubjectsStatus.failure, errorMessage: f.message),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
