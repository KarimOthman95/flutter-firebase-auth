import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignOut useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignOut(repository);
  });

  test('delegates to AuthRepository.signOut', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await useCase();

    verify(() => repository.signOut()).called(1);
  });

  test('propagates Failure from repository', () async {
    when(() => repository.signOut())
        .thenThrow(const NetworkFailure('No connection'));

    await expectLater(() => useCase(), throwsA(isA<NetworkFailure>()));
  });
}
