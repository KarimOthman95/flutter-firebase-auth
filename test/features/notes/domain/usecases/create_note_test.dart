import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late CreateNote useCase;

  setUp(() {
    repository = MockNotesRepository();
    useCase = CreateNote(repository);
  });

  test('trims title and delegates to NotesRepository.createNote', () async {
    when(
      () => repository.createNote(
        subjectId: 's1',
        title: 'OSI Model',
        content: '7 layers',
      ),
    ).thenAnswer((_) async => 'n1');

    final id = await useCase(
      subjectId: 's1',
      title: '  OSI Model  ',
      content: '7 layers',
    );

    expect(id, 'n1');
    verify(
      () => repository.createNote(
        subjectId: 's1',
        title: 'OSI Model',
        content: '7 layers',
      ),
    ).called(1);
  });

  test(
    'throws ValidationFailure when title is empty or exceeds 80 chars',
    () async {
      await expectLater(
        () => useCase(subjectId: 's1', title: '  ', content: 'Body'),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => useCase(subjectId: 's1', title: 'T' * 81, content: 'Body'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );
    },
  );

  test('propagates NetworkFailure from repository', () async {
    when(
      () => repository.createNote(
        subjectId: 's1',
        title: 'OSI Model',
        content: '7 layers',
      ),
    ).thenThrow(const NetworkFailure('No connection'));

    await expectLater(
      () => useCase(subjectId: 's1', title: 'OSI Model', content: '7 layers'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
