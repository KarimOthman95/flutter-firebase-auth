import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/get_note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads the note for [StudyHubPage] (F3).
class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this._getNote) : super(const StudyHubState());

  final GetNote _getNote;

  Future<void> loadNote({
    required String subjectId,
    required String noteId,
  }) async {
    emit(state.copyWith(status: StudyHubStatus.loading, clearError: true));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(StudyHubState(status: StudyHubStatus.success, note: note));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: StudyHubStatus.failure, errorMessage: f.message),
      );
    }
  }
}
