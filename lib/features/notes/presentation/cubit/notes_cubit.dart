import 'dart:async';

import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/watch_notes.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/notes_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages the live list of notes for a subject (F2).
class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._watchNotes) : super(const NotesState());

  final WatchNotes _watchNotes;
  StreamSubscription<List<Note>>? _subscription;

  void start(String subjectId) {
    emit(state.copyWith(status: NotesStatus.loading, clearError: true));
    _subscription?.cancel();
    _subscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) return;
        emit(NotesState(status: NotesStatus.success, notes: notes));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Could not load notes.';
        emit(
          state.copyWith(status: NotesStatus.failure, errorMessage: message),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
