import 'dart:convert';

import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/study_tools/data/parsers/study_ai_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StudyAiParser.parseQuiz', () {
    Map<String, dynamic> validQuizJson({int count = 5}) => {
      'questions': List.generate(
        count,
        (i) => {
          'question': 'Question $i?',
          'options': ['Opt A', 'Opt B', 'Opt C', 'Opt D'],
          'correctIndex': i % 4,
          'explanation': 'Explanation for $i.',
        },
      ),
    };

    test('parses valid JSON into 5 QuizQuestions', () {
      final result = StudyAiParser.parseQuiz(jsonEncode(validQuizJson()));

      expect(result, hasLength(5));
      expect(result.first.question, 'Question 0?');
      expect(result.first.options, ['Opt A', 'Opt B', 'Opt C', 'Opt D']);
      expect(result.first.correctIndex, 0);
      expect(result.first.explanation, 'Explanation for 0.');
    });

    test('throws AiFailure on malformed JSON', () {
      expect(
        () => StudyAiParser.parseQuiz('{not valid json'),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure when question count is not 5', () {
      expect(
        () => StudyAiParser.parseQuiz(jsonEncode(validQuizJson(count: 4))),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure when correctIndex is out of range', () {
      final json = validQuizJson();
      (json['questions'] as List)[0]['correctIndex'] = 4;

      expect(
        () => StudyAiParser.parseQuiz(jsonEncode(json)),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  group('StudyAiParser.parseFlashcards', () {
    Map<String, dynamic> validCardsJson({int count = 8}) => {
      'cards': List.generate(
        count,
        (i) => {'front': 'Term $i', 'back': 'Answer $i'},
      ),
    };

    test('parses valid JSON into 8 Flashcards', () {
      final result = StudyAiParser.parseFlashcards(
        jsonEncode(validCardsJson()),
      );

      expect(result, hasLength(8));
      expect(result.first.front, 'Term 0');
      expect(result.first.back, 'Answer 0');
    });

    test('throws AiFailure when card count is not 8', () {
      expect(
        () =>
            StudyAiParser.parseFlashcards(jsonEncode(validCardsJson(count: 7))),
        throwsA(isA<AiFailure>()),
      );
    });
  });
}
