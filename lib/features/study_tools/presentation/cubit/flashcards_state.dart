import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';

enum FlashcardsStatus { initial, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.initial,
    this.cards = const [],
    this.currentIndex = 0,
    this.isFlipped = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int currentIndex;
  final bool isFlipped;
  final String? errorMessage;

  FlashcardsState copyWith({
    FlashcardsStatus? status,
    List<Flashcard>? cards,
    int? currentIndex,
    bool? isFlipped,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FlashcardsState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    cards,
    currentIndex,
    isFlipped,
    errorMessage,
  ];
}
