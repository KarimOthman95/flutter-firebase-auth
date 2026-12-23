import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late GenerateFlashcards useCase;

  final validNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Biology',
    content: 'C' * 200,
  );

  final shortNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Short',
    content: 'C' * 100,
  );

  final cards = List.generate(
    8,
    (i) => Flashcard(front: 'Term $i', back: 'Definition $i'),
  );

  setUpAll(() {
    registerFallbackValue(validNote);
  });

  setUp(() {
    aiRepository = MockStudyAiRepository();
    useCase = GenerateFlashcards(aiRepository);
  });

  test('returns 8 flashcards on success', () async {
    when(() => aiRepository.generateFlashcards(validNote))
        .thenAnswer((_) async => cards);

    final result = await useCase(validNote);

    expect(result, cards);
    verify(() => aiRepository.generateFlashcards(validNote)).called(1);
  });

  test(
    'throws ValidationFailure when note content is shorter than 200 chars',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => aiRepository.generateFlashcards(any()));
    },
  );

  test('propagates AiFailure when StudyAiRepository fails', () async {
    when(() => aiRepository.generateFlashcards(validNote))
        .thenThrow(const AiFailure('AI failed'));

    await expectLater(() => useCase(validNote), throwsA(isA<AiFailure>()));
  });
}
