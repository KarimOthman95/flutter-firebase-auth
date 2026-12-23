import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/update_display_name.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = UpdateDisplayName(repository);
  });

  test(
    'trims name and delegates to AuthRepository.updateDisplayName',
    () async {
      when(() => repository.updateDisplayName('Karim O'))
          .thenAnswer((_) async {});

      await useCase('  Karim O  ');

      verify(() => repository.updateDisplayName('Karim O')).called(1);
    },
  );

  test('throws ValidationFailure when name is too short or too long', () async {
    await expectLater(() => useCase('A'), throwsA(isA<ValidationFailure>()));
    await expectLater(
      () => useCase('A' * 41),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.updateDisplayName(any()));
  });
}
