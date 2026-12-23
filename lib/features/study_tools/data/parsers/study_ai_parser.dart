import 'dart:convert';

import 'package:flutter_application_1/core/ai/ai_config.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';

/// Defensive JSON parser for structured AI responses (F3 § 5, § 7).
abstract final class StudyAiParser {
  static const String _invalidMessage = "AI couldn't generate this. Try again.";

  /// Parses [rawJson] into exactly [AiConfig.quizQuestionCount] questions.
  static List<QuizQuestion> parseQuiz(String? rawJson) {
    final root = _decodeObject(rawJson);
    final items = root['questions'];
    if (items is! List || items.length != AiConfig.quizQuestionCount) {
      throw const AiFailure(_invalidMessage);
    }

    return items.map(_parseQuestion).toList(growable: false);
  }

  /// Parses [rawJson] into exactly [AiConfig.flashcardCount] flashcards.
  static List<Flashcard> parseFlashcards(String? rawJson) {
    final root = _decodeObject(rawJson);
    final items = root['cards'];
    if (items is! List || items.length != AiConfig.flashcardCount) {
      throw const AiFailure(_invalidMessage);
    }

    return items.map(_parseFlashcard).toList(growable: false);
  }

  static Map<String, dynamic> _decodeObject(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      throw const AiFailure(_invalidMessage);
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        throw const AiFailure(_invalidMessage);
      }
      return decoded;
    } on FormatException {
      throw const AiFailure(_invalidMessage);
    }
  }

  static QuizQuestion _parseQuestion(Object? item) {
    if (item is! Map<String, dynamic>) {
      throw const AiFailure(_invalidMessage);
    }
    final question = item['question'];
    final options = item['options'];
    final correctIndex = item['correctIndex'];
    final explanation = item['explanation'];

    if (question is! String ||
        question.trim().isEmpty ||
        options is! List ||
        options.length != 4 ||
        correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex > 3 ||
        explanation is! String ||
        explanation.trim().isEmpty) {
      throw const AiFailure(_invalidMessage);
    }

    final parsedOptions = <String>[];
    for (final opt in options) {
      if (opt is! String || opt.trim().isEmpty) {
        throw const AiFailure(_invalidMessage);
      }
      parsedOptions.add(opt.trim());
    }

    return QuizQuestion(
      question: question.trim(),
      options: parsedOptions,
      correctIndex: correctIndex,
      explanation: explanation.trim(),
    );
  }

  static Flashcard _parseFlashcard(Object? item) {
    if (item is! Map<String, dynamic>) {
      throw const AiFailure(_invalidMessage);
    }
    final front = item['front'];
    final back = item['back'];
    if (front is! String ||
        front.trim().isEmpty ||
        back is! String ||
        back.trim().isEmpty) {
      throw const AiFailure(_invalidMessage);
    }

    return Flashcard(front: front.trim(), back: back.trim());
  }
}
