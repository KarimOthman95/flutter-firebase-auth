import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject useCase;

  setUp(() {
    repository = MockSubjectsRepository();
    useCase = CreateSubject(repository);
  });

  test(
    'trims name and delegates to SubjectsRepository.createSubject',
    () async {
      when(
        () => repository.createSubject(name: 'Algebra', colorValue: 0xFF6750A4),
      ).thenAnswer((_) async {});

      await useCase(name: '  Algebra  ', colorValue: 0xFF6750A4);

      verify(
        () => repository.createSubject(name: 'Algebra', colorValue: 0xFF6750A4),
      ).called(1);
    },
  );

  test(
    'throws ValidationFailure when name is empty or exceeds 40 chars',
    () async {
      await expectLater(
        () => useCase(name: '   ', colorValue: 0xFF6750A4),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => useCase(name: 'A' * 41, colorValue: 0xFF6750A4),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      );
    },
  );

  test('propagates NetworkFailure from repository', () async {
    when(
      () => repository.createSubject(name: 'Algebra', colorValue: 0xFF6750A4),
    ).thenThrow(const NetworkFailure('No connection'));

    await expectLater(
      () => useCase(name: 'Algebra', colorValue: 0xFF6750A4),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
