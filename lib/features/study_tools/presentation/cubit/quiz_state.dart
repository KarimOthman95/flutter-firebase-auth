import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';

enum QuizStatus { initial, loading, success, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const [],
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.score = 0,
    this.isCompleted = false,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final int score;
  final bool isCompleted;
  final String? errorMessage;

  QuizQuestion? get currentQuestion =>
      currentIndex >= 0 && currentIndex < questions.length
      ? questions[currentIndex]
      : null;

  bool get hasAnsweredCurrent => selectedOptionIndex != null;

  QuizState copyWith({
    QuizStatus? status,
    List<QuizQuestion>? questions,
    int? currentIndex,
    int? selectedOptionIndex,
    int? score,
    bool? isCompleted,
    String? errorMessage,
    bool clearSelectedOption = false,
    bool clearError = false,
  }) {
    return QuizState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionIndex: clearSelectedOption
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    questions,
    currentIndex,
    selectedOptionIndex,
    score,
    isCompleted,
    errorMessage,
  ];
}
