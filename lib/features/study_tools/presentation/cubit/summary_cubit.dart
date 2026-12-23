import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages AI summary generation and saved summary display (F3.1, F3.4).
class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote) : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  /// Initializes state from an existing [note], showing saved summary if present.
  void loadFromNote(Note note) {
    final existing = note.summary?.trim();
    if (existing == null || existing.isEmpty) {
      emit(const SummaryState());
      return;
    }

    final isStale =
        note.updatedAt != null &&
        note.summaryUpdatedAt != null &&
        note.updatedAt!.isAfter(note.summaryUpdatedAt!);

    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: existing,
        summaryUpdatedAt: note.summaryUpdatedAt,
        isNoteStale: isStale,
      ),
    );
  }

  /// Generates (or regenerates) the summary for [note] and persists it.
  Future<void> generate(Note note) async {
    emit(state.copyWith(status: SummaryStatus.loading, clearError: true));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: DateTime.now(),
          isNoteStale: false,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: SummaryStatus.failure, errorMessage: f.message),
      );
    }
  }
}
