import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Handles email/password sign-in state (F1 AC4–AC6).
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> signIn({required String email, required String password}) async {
    emit(state.copyWith(status: LoginStatus.loading, clearError: true));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(const LoginState(status: LoginStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.failure, errorMessage: f.message));
    }
  }
}
