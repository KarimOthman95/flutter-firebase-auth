import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';

/// Signs out the current user (F1 AC12).
class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
