import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = RenameSubject(repository);
  });

  test(
    'trims name and delegates to SubjectsRepository.renameSubject',
    () async {
      when(() => repository.renameSubject(subjectId: 's1', name: 'Networks'))
          .thenAnswer((_) async {});

      await useCase(subjectId: 's1', name: '  Networks  ');

      verify(() => repository.renameSubject(subjectId: 's1', name: 'Networks'))
          .called(1);
    },
  );

  test('throws ValidationFailure when name is empty', () async {
    await expectLater(
      () => useCase(subjectId: 's1', name: '   '),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    );
  });

  test('propagates NetworkFailure from repository', () async {
    when(() => repository.renameSubject(subjectId: 's1', name: 'Networks'))
        .thenThrow(const NetworkFailure('Failed'));

    await expectLater(
      () => useCase(subjectId: 's1', name: 'Networks'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
