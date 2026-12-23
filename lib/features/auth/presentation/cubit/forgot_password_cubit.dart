import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/send_password_reset.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles password reset email requests (F1 AC9).
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  Future<void> sendReset(String email) async {
    emit(const ForgotPasswordState(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email);
      if (isClosed) return;
      emit(const ForgotPasswordState(status: ForgotPasswordStatus.sent));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: f.message,
        ),
      );
    }
  }
}
