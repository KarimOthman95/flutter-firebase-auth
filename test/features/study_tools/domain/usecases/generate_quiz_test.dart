import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late GenerateQuiz useCase;

  final validNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Algebra',
    content: 'B' * 200,
  );

  final shortNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Short',
    content: 'B' * 150,
  );

  final questions = List.generate(
    5,
    (i) => QuizQuestion(
      question: 'Q$i?',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
      explanation: 'Because A.',
    ),
  );

  setUpAll(() {
    registerFallbackValue(validNote);
  });

  setUp(() {
    aiRepository = MockStudyAiRepository();
    useCase = GenerateQuiz(aiRepository);
  });

  test('returns 5 quiz questions on success', () async {
    when(() => aiRepository.generateQuiz(validNote))
        .thenAnswer((_) async => questions);

    final result = await useCase(validNote);

    expect(result, questions);
    verify(() => aiRepository.generateQuiz(validNote)).called(1);
  });

  test(
    'throws ValidationFailure when note content is shorter than 200 chars',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => aiRepository.generateQuiz(any()));
    },
  );

  test('propagates AiFailure when StudyAiRepository fails', () async {
    when(() => aiRepository.generateQuiz(validNote))
        .thenThrow(const AiFailure('AI failed'));

    await expectLater(() => useCase(validNote), throwsA(isA<AiFailure>()));
  });
}
