import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/register.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/register_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles account registration state (F1 AC1–AC3).
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    emit(state.copyWith(status: RegisterStatus.loading, clearError: true));
    try {
      await _register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      emit(const RegisterState(status: RegisterStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        RegisterState(status: RegisterStatus.failure, errorMessage: f.message),
      );
    }
  }
}
