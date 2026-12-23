import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/send_password_reset.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SendPasswordReset(repository);
  });

  test('trims and lowercases email before calling sendPasswordReset', () async {
    when(() => repository.sendPasswordReset('karim@uni.edu'))
        .thenAnswer((_) async {});

    await useCase('  Karim@Uni.EDU ');

    verify(() => repository.sendPasswordReset('karim@uni.edu')).called(1);
  });

  test('throws ValidationFailure on invalid email', () async {
    await expectLater(
      () => useCase('invalid'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(any()));
  });
}
