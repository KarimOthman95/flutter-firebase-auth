import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/validation/auth_validators.dart';

/// Updates the current user's display name (F1 AC11).
class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<void> call(String displayName) {
    final nameError = AuthValidators.validateDisplayName(displayName);
    if (nameError != null) throw ValidationFailure(nameError);

    return _repository.updateDisplayName(displayName.trim());
  }
}
