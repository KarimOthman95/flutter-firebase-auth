import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Manages AI quiz generation, question progression, and scoring (F3.2).
class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  Future<void> generate(Note note) async {
    emit(state.copyWith(status: QuizStatus.loading, clearError: true));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.success, questions: questions));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(state.copyWith(status: QuizStatus.failure, errorMessage: f.message));
    }
  }

  void selectAnswer(int optionIndex) {
    final question = state.currentQuestion;
    if (state.status != QuizStatus.success ||
        question == null ||
        state.hasAnsweredCurrent ||
        state.isCompleted) {
      return;
    }

    final isCorrect = optionIndex == question.correctIndex;
    emit(
      state.copyWith(
        selectedOptionIndex: optionIndex,
        score: isCorrect ? state.score + 1 : state.score,
      ),
    );
  }

  void nextQuestion() {
    if (!state.hasAnsweredCurrent) return;
    if (state.currentIndex + 1 >= state.questions.length) {
      emit(state.copyWith(isCompleted: true, clearSelectedOption: true));
      return;
    }
    emit(
      state.copyWith(
        currentIndex: state.currentIndex + 1,
        clearSelectedOption: true,
      ),
    );
  }

  void retrySameQuiz() {
    if (state.questions.isEmpty) return;
    emit(QuizState(status: QuizStatus.success, questions: state.questions));
  }
}
