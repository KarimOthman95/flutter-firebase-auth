import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/delete_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/get_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/update_note.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages loading, saving, and deleting a note in the editor (F2).
class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  Future<void> load({required String subjectId, String? noteId}) async {
    if (noteId == null) {
      emit(const NoteEditorState(status: NoteEditorStatus.ready));
      return;
    }

    emit(state.copyWith(status: NoteEditorStatus.loading, clearError: true));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.ready, note: note));
    } on NotFoundFailure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.notFound,
          errorMessage: f.message,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }

  Future<void> save({
    required String subjectId,
    String? noteId,
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving, clearError: true));
    try {
      if (noteId == null) {
        await _createNote(subjectId: subjectId, title: title, content: content);
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.saved));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }

  Future<void> delete({
    required String subjectId,
    required String noteId,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving, clearError: true));
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }
}
