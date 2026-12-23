import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  setUp(() {
    signIn = MockSignIn();
  });

  group('LoginCubit', () {
    blocTest<LoginCubit, LoginState>(
      'emits [loading, success] when SignIn succeeds',
      build: () {
        when(() => signIn(email: 'a@b.com', password: 'password123'))
            .thenAnswer((_) async {});
        return LoginCubit(signIn);
      },
      act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'password123'),
      expect: () => const [
        LoginState(status: LoginStatus.loading),
        LoginState(status: LoginStatus.success),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [loading, failure] when SignIn throws AuthFailure',
      build: () {
        when(() => signIn(email: 'a@b.com', password: 'wrong'))
            .thenThrow(const AuthFailure('Wrong email or password'));
        return LoginCubit(signIn);
      },
      act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'wrong'),
      expect: () => const [
        LoginState(status: LoginStatus.loading),
        LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ],
    );
  });
}
