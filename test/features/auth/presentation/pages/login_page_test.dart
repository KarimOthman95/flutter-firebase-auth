import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/sign_in.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/login_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSignIn extends Mock implements SignIn {}

void main() {
  late MockSignIn signIn;

  setUp(() async {
    await sl.reset();
    signIn = MockSignIn();
    sl.registerFactory<LoginCubit>(() => LoginCubit(signIn));
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('shows progress indicator and disables Sign in while loading', (
    tester,
  ) async {
    final completer = Completer<void>();
    when(() => signIn(email: 'a@b.com', password: 'password123'))
        .thenAnswer((_) => completer.future);

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
