import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';

/// Generates a 5-question multiple-choice quiz from a note (F3.2).
class GenerateQuiz {
  const GenerateQuiz(this._aiRepository);

  static const int minNoteLength = 200;

  final StudyAiRepository _aiRepository;

  Future<List<QuizQuestion>> call(Note note) {
    if (note.content.trim().length < minNoteLength) {
      throw const ValidationFailure(
        'Write at least 200 characters to use AI tools',
      );
    }
    return _aiRepository.generateQuiz(note);
  }
}
