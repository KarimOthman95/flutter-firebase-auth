import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages AI flashcard generation, flipping, and deck navigation (F3.3).
class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(state.copyWith(status: FlashcardsStatus.loading, clearError: true));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.success, cards: cards));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FlashcardsStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }

  void flipCard() {
    if (state.status != FlashcardsStatus.success || state.cards.isEmpty) return;
    emit(state.copyWith(isFlipped: !state.isFlipped));
  }

  void nextCard() {
    if (state.currentIndex + 1 >= state.cards.length) return;
    emit(
      state.copyWith(currentIndex: state.currentIndex + 1, isFlipped: false),
    );
  }

  void previousCard() {
    if (state.currentIndex <= 0) return;
    emit(
      state.copyWith(currentIndex: state.currentIndex - 1, isFlipped: false),
    );
  }

  void setIndex(int index) {
    if (index < 0 ||
        index >= state.cards.length ||
        index == state.currentIndex) {
      return;
    }
    emit(state.copyWith(currentIndex: index, isFlipped: false));
  }
}
