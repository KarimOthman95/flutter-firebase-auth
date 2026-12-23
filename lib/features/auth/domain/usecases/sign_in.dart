import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/validation/auth_validators.dart';

/// Signs in with email and password after pure-Dart validation (F1 AC4).
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);

    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) throw ValidationFailure(passwordError);

    return _repository.signIn(
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
