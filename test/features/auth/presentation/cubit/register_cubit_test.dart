import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/register.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/register_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/register_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRegister extends Mock implements Register {}

void main() {
  late MockRegister register;

  setUp(() {
    register = MockRegister();
  });

  group('RegisterCubit', () {
    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, success] when Register succeeds',
      build: () {
        when(
          () => register(
            displayName: 'Karim',
            email: 'a@b.com',
            password: 'password123',
            confirmPassword: 'password123',
          ),
        ).thenAnswer((_) async {});
        return RegisterCubit(register);
      },
      act: (cubit) => cubit.register(
        displayName: 'Karim',
        email: 'a@b.com',
        password: 'password123',
        confirmPassword: 'password123',
      ),
      expect: () => const [
        RegisterState(status: RegisterStatus.loading),
        RegisterState(status: RegisterStatus.success),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, failure] when Register throws AuthFailure',
      build: () {
        when(
          () => register(
            displayName: 'Karim',
            email: 'a@b.com',
            password: 'password123',
            confirmPassword: 'password123',
          ),
        ).thenThrow(const AuthFailure('This email is already used'));
        return RegisterCubit(register);
      },
      act: (cubit) => cubit.register(
        displayName: 'Karim',
        email: 'a@b.com',
        password: 'password123',
        confirmPassword: 'password123',
      ),
      expect: () => const [
        RegisterState(status: RegisterStatus.loading),
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ],
    );
  });
}
