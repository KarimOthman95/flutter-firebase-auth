import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignIn useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignIn(repository);
  });

  test(
    'trims and lowercases email before calling AuthRepository.signIn',
    () async {
      when(
        () => repository.signIn(
          email: 'student@uni.edu',
          password: 'password123',
        ),
      ).thenAnswer((_) async {});

      await useCase(email: '  Student@Uni.EDU ', password: 'password123');

      verify(
        () => repository.signIn(
          email: 'student@uni.edu',
          password: 'password123',
        ),
      ).called(1);
    },
  );

  test('throws ValidationFailure on invalid email or short password', () async {
    await expectLater(
      () => useCase(email: 'bad-email', password: 'password123'),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      () => useCase(email: 'a@b.com', password: '123'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  test('propagates AuthFailure from repository', () async {
    when(
      () =>
          repository.signIn(email: 'student@uni.edu', password: 'password123'),
    ).thenThrow(const AuthFailure('Wrong email or password'));

    await expectLater(
      () => useCase(email: 'student@uni.edu', password: 'password123'),
      throwsA(isA<AuthFailure>()),
    );
  });
}
