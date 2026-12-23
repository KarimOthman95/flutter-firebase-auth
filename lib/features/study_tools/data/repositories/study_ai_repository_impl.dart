import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/core/ai/ai_config.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/data/parsers/study_ai_parser.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Firebase AI Logic implementation of [StudyAiRepository] (F3 § 6).
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._firebaseAi);

  final FirebaseAI _firebaseAi;

  static const String _summaryPrompt =
      'Summarize the following student note into 3 to 6 concise bullet points '
      'starting with "- ". Write the summary in the exact same language as the '
      'note (for example, French or Arabic if the note is in French or Arabic). '
      'Return only the bullet points.';

  static const String _quizPrompt =
      'Create a multiple-choice quiz with exactly 5 questions based only on '
      'the following student note. Each question must have 4 options, 1 correct '
      'answer (correctIndex 0 to 3), and a one-sentence explanation. Write all '
      'text in the exact same language as the note.';

  static const String _flashcardsPrompt =
      'Create exactly 8 study flashcards based only on the following student '
      'note. Each card has a front (question or key term) and a back (concise '
      'answer of at most 30 words). Write all text in the exact same language '
      'as the note.';

  static final Schema _quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(items: Schema.string()),
            'correctIndex': Schema.integer(),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  @override
  Future<String> summarize(Note note) async {
    try {
      final model = _firebaseAi.generativeModel(model: AiConfig.model);
      final response = await model.generateContent([
        Content.text('$_summaryPrompt\n\n${_notePayload(note)}'),
      ]);
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw const AiFailure("AI couldn't generate this. Try again.");
      }
      return text;
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapAiError(e.message);
    } on FirebaseException catch (e) {
      throw _mapAiError(e.message);
    } catch (_) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    try {
      final model = _firebaseAi.generativeModel(
        model: AiConfig.model,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: _quizSchema,
        ),
      );
      final response = await model.generateContent([
        Content.text('$_quizPrompt\n\n${_notePayload(note)}'),
      ]);
      return StudyAiParser.parseQuiz(response.text);
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapAiError(e.message);
    } on FirebaseException catch (e) {
      throw _mapAiError(e.message);
    } catch (_) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    try {
      final model = _firebaseAi.generativeModel(
        model: AiConfig.model,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: _flashcardsSchema,
        ),
      );
      final response = await model.generateContent([
        Content.text('$_flashcardsPrompt\n\n${_notePayload(note)}'),
      ]);
      return StudyAiParser.parseFlashcards(response.text);
    } on Failure {
      rethrow;
    } on FirebaseAIException catch (e) {
      throw _mapAiError(e.message);
    } on FirebaseException catch (e) {
      throw _mapAiError(e.message);
    } catch (_) {
      throw const AiFailure("AI couldn't generate this. Try again.");
    }
  }

  /// Sends ONLY the note's title and content (F3 AC12).
  String _notePayload(Note note) {
    final content = note.content.length > AiConfig.maxNoteChars
        ? note.content.substring(0, AiConfig.maxNoteChars)
        : note.content;
    return 'Title: ${note.title}\n\nContent:\n$content';
  }

  AiFailure _mapAiError(String? message) {
    final lower = (message ?? '').toLowerCase();
    if (lower.contains('quota') ||
        lower.contains('resource_exhausted') ||
        lower.contains('resource-exhausted') ||
        lower.contains('unavailable') ||
        lower.contains('429') ||
        lower.contains('503')) {
      return const AiFailure('AI is busy right now. Try again later.');
    }
    return const AiFailure("AI couldn't generate this. Try again.");
  }
}
