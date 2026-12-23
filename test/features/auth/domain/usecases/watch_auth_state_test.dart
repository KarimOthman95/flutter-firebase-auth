import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late WatchAuthState useCase;

  setUp(() {
    repository = MockAuthRepository();
    useCase = WatchAuthState(repository);
  });

  test('emits auth state stream from AuthRepository', () async {
    const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Ali');
    when(() => repository.authStateChanges())
        .thenAnswer((_) => Stream.value(user));

    expect(useCase(), emits(user));
  });
}
