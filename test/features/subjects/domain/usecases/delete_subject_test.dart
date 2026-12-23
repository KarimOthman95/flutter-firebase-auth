import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late DeleteSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = DeleteSubject(repository);
  });

  test('delegates to SubjectsRepository.deleteSubject', () async {
    when(() => repository.deleteSubject('s1')).thenAnswer((_) async {});

    await useCase('s1');

    verify(() => repository.deleteSubject('s1')).called(1);
  });

  test('propagates NetworkFailure from repository', () async {
    when(() => repository.deleteSubject('s1'))
        .thenThrow(const NetworkFailure('Failed'));

    await expectLater(() => useCase('s1'), throwsA(isA<NetworkFailure>()));
  });
}
