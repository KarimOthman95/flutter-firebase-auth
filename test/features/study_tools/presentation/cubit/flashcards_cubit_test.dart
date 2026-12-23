import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late MockGenerateFlashcards generateFlashcards;

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'History',
    content: 'C' * 200,
  );

  final cards = List.generate(
    8,
    (i) => Flashcard(front: 'Front $i', back: 'Back $i'),
  );

  setUpAll(() {
    registerFallbackValue(note);
  });

  setUp(() {
    generateFlashcards = MockGenerateFlashcards();
  });

  group('FlashcardsCubit', () {
    blocTest<FlashcardsCubit, FlashcardsState>(
      'emits [loading, success] when GenerateFlashcards succeeds',
      build: () {
        when(() => generateFlashcards(note)).thenAnswer((_) async => cards);
        return FlashcardsCubit(generateFlashcards);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const FlashcardsState(status: FlashcardsStatus.loading),
        FlashcardsState(status: FlashcardsStatus.success, cards: cards),
      ],
    );

    blocTest<FlashcardsCubit, FlashcardsState>(
      'emits [loading, failure] when GenerateFlashcards throws AiFailure',
      build: () {
        when(
          () => generateFlashcards(note),
        ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));
        return FlashcardsCubit(generateFlashcards);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const FlashcardsState(status: FlashcardsStatus.loading),
        const FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    blocTest<FlashcardsCubit, FlashcardsState>(
      'flips card and resets flip state on next/previous navigation',
      build: () {
        when(() => generateFlashcards(note)).thenAnswer((_) async => cards);
        return FlashcardsCubit(generateFlashcards);
      },
      act: (cubit) async {
        await cubit.generate(note);
        cubit.flipCard();
        cubit.nextCard();
        cubit.previousCard();
      },
      verify: (cubit) {
        expect(cubit.state.currentIndex, 0);
        expect(cubit.state.isFlipped, isFalse);
      },
    );
  });
}
