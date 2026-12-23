import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/update_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late UpdateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = UpdateNote(repository);
  });

  test('trims title and delegates to NotesRepository.updateNote', () async {
    when(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated',
        content: 'New body',
      ),
    ).thenAnswer((_) async {});

    await useCase(
      subjectId: 's1',
      noteId: 'n1',
      title: '  Updated ',
      content: 'New body',
    );

    verify(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated',
        content: 'New body',
      ),
    ).called(1);
  });

  test('throws ValidationFailure when title is empty', () async {
    await expectLater(
      () => useCase(subjectId: 's1', noteId: 'n1', title: '', content: 'Body'),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('propagates NetworkFailure from repository', () async {
    when(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated',
        content: 'New body',
      ),
    ).thenThrow(const NetworkFailure('Failed'));

    await expectLater(
      () => useCase(
        subjectId: 's1',
        noteId: 'n1',
        title: 'Updated',
        content: 'New body',
      ),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
