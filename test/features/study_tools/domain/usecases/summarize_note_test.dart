import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockStudyAiRepository aiRepository;
  late MockNotesRepository notesRepository;
  late SummarizeNote useCase;

  final validNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'TCP/IP',
    content: 'A' * 200,
  );

  final shortNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Short',
    content: 'A' * 199,
  );

  setUpAll(() {
    registerFallbackValue(validNote);
  });

  setUp(() {
    aiRepository = MockStudyAiRepository();
    notesRepository = MockNotesRepository();
    useCase = SummarizeNote(aiRepository, notesRepository);
  });

  test('generates summary and saves it via NotesRepository', () async {
    const generated = '- Point 1\n- Point 2\n- Point 3';
    when(() => aiRepository.summarize(validNote))
        .thenAnswer((_) async => generated);
    when(
      () => notesRepository.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: generated,
      ),
    ).thenAnswer((_) async {});

    final result = await useCase(validNote);

    expect(result, generated);
    verify(() => aiRepository.summarize(validNote)).called(1);
    verify(
      () => notesRepository.updateSummary(
        subjectId: 's1',
        noteId: 'n1',
        summary: generated,
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when note content is shorter than 200 chars',
    () async {
      await expectLater(
        () => useCase(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => aiRepository.summarize(any()));
    },
  );

  test('propagates AiFailure when StudyAiRepository fails', () async {
    when(() => aiRepository.summarize(validNote))
        .thenThrow(const AiFailure('AI failed'));

    await expectLater(() => useCase(validNote), throwsA(isA<AiFailure>()));
    verifyNever(
      () => notesRepository.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    );
  });
}
