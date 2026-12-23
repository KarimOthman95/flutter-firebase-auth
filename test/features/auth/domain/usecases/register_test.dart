import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/register.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late Register useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = Register(repository);
  });

  test(
    'trims name and lowercases email before calling AuthRepository.register',
    () async {
      when(
        () => repository.register(
          displayName: 'Karim',
          email: 'karim@uni.edu',
          password: 'password123',
        ),
      ).thenAnswer((_) async {});

      await useCase(
        displayName: '  Karim ',
        email: ' Karim@Uni.EDU ',
        password: 'password123',
        confirmPassword: 'password123',
      );

      verify(
        () => repository.register(
          displayName: 'Karim',
          email: 'karim@uni.edu',
          password: 'password123',
        ),
      ).called(1);
    },
  );

  test('throws ValidationFailure when confirmation does not match', () async {
    await expectLater(
      () => useCase(
        displayName: 'Karim',
        email: 'karim@uni.edu',
        password: 'password123',
        confirmPassword: 'otherpassword',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  test('propagates AuthFailure from repository', () async {
    when(
      () => repository.register(
        displayName: 'Karim',
        email: 'karim@uni.edu',
        password: 'password123',
      ),
    ).thenThrow(const AuthFailure('This email is already used'));

    await expectLater(
      () => useCase(
        displayName: 'Karim',
        email: 'karim@uni.edu',
        password: 'password123',
        confirmPassword: 'password123',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });
}
