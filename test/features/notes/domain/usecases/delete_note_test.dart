import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/delete_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late DeleteNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = DeleteNote(repository);
  });

  test('delegates to NotesRepository.deleteNote', () async {
    when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .thenAnswer((_) async {});

    await useCase(subjectId: 's1', noteId: 'n1');

    verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .called(1);
  });

  test('propagates NetworkFailure from repository', () async {
    when(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .thenThrow(const NetworkFailure('Failed'));

    await expectLater(
      () => useCase(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
