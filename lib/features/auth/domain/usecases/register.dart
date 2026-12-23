import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/validation/auth_validators.dart';

/// Registers a new student account and creates their profile document (F1 AC1).
class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final nameError = AuthValidators.validateDisplayName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);

    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) throw ValidationFailure(emailError);

    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) throw ValidationFailure(passwordError);

    final confirmError = AuthValidators.validateConfirmPassword(
      password,
      confirmPassword,
    );
    if (confirmError != null) throw ValidationFailure(confirmError);

    return _repository.register(
      displayName: displayName.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
