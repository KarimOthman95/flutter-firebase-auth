import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;

  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Networking',
    content: 'B' * 200,
  );

  final questions = List.generate(
    5,
    (i) => QuizQuestion(
      question: 'Q$i?',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 1,
      explanation: 'B is correct.',
    ),
  );

  setUpAll(() {
    registerFallbackValue(note);
  });

  setUp(() {
    generateQuiz = MockGenerateQuiz();
  });

  group('QuizCubit', () {
    blocTest<QuizCubit, QuizState>(
      'emits [loading, success] when GenerateQuiz succeeds',
      build: () {
        when(() => generateQuiz(note)).thenAnswer((_) async => questions);
        return QuizCubit(generateQuiz);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const QuizState(status: QuizStatus.loading),
        QuizState(status: QuizStatus.success, questions: questions),
      ],
    );

    blocTest<QuizCubit, QuizState>(
      'emits [loading, failure] when GenerateQuiz throws AiFailure',
      build: () {
        when(
          () => generateQuiz(note),
        ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));
        return QuizCubit(generateQuiz);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const QuizState(status: QuizStatus.loading),
        const QuizState(
          status: QuizStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    blocTest<QuizCubit, QuizState>(
      'tracks score across right and wrong answers and completes on last question',
      build: () {
        when(() => generateQuiz(note)).thenAnswer((_) async => questions);
        return QuizCubit(generateQuiz);
      },
      act: (cubit) async {
        await cubit.generate(note);
        cubit.selectAnswer(1); // right -> score 1
        cubit.nextQuestion();
        cubit.selectAnswer(0); // wrong -> score 1
        cubit.nextQuestion();
        cubit.selectAnswer(1); // right -> score 2
        cubit.nextQuestion();
        cubit.selectAnswer(2); // wrong -> score 2
        cubit.nextQuestion();
        cubit.selectAnswer(1); // right -> score 3
        cubit.nextQuestion();
      },
      verify: (cubit) {
        expect(cubit.state.isCompleted, isTrue);
        expect(cubit.state.score, 3);
      },
    );

    blocTest<QuizCubit, QuizState>(
      'retrySameQuiz resets score and index while keeping questions',
      build: () {
        when(() => generateQuiz(note)).thenAnswer((_) async => questions);
        return QuizCubit(generateQuiz);
      },
      act: (cubit) async {
        await cubit.generate(note);
        cubit.selectAnswer(1);
        cubit.nextQuestion();
        cubit.retrySameQuiz();
      },
      verify: (cubit) {
        expect(cubit.state.status, QuizStatus.success);
        expect(cubit.state.questions, questions);
        expect(cubit.state.currentIndex, 0);
        expect(cubit.state.score, 0);
        expect(cubit.state.isCompleted, isFalse);
      },
    );
  });
}
