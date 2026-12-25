import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_app.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Future<void> open(WidgetTester tester) async {
    await pumpApp(tester, repository);
    await tester.tap(find.text(AppStrings.auth.goToRegister));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.enterText(usernameField, 'alice');
    await tester.enterText(emailField, 'alice@example.com');
    await tester.enterText(passwordField, 'Secr3tPwd1');
    await tester.tap(registerButton);
    await tester.pump();
  }

  testWidgets('a success opens the shop and welcomes the customer', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await submit(tester);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.shell.shopComing), findsOneWidget);
    expect(find.text(AppStrings.auth.registerSuccess), findsOneWidget);
  });

  testWidgets('wrong fields are explained and not sent', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.enterText(usernameField, 'ab');
    await tester.enterText(emailField, 'nope');
    await tester.enterText(passwordField, 'short');
    await tester.tap(registerButton);
    await tester.pump();

    expect(find.text(AppStrings.auth.usernameValidation), findsOneWidget);
    expect(find.text(AppStrings.auth.emailInvalid), findsOneWidget);
    expect(find.text(AppStrings.auth.passwordValidation), findsOneWidget);
    expect(banner, findsNothing);
    expect(repository.submitted, isEmpty);
  });

  testWidgets('the button is off and spins while waiting', (
    WidgetTester tester,
  ) async {
    final Completer<Either<Failure, Session>> answer =
        Completer<Either<Failure, Session>>();
    repository.answer = (_) => answer.future;
    await open(tester);
    await submit(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(isEnabled(tester, registerButton), isFalse);

    answer.complete(const Left(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(isEnabled(tester, registerButton), isTrue);
  });

  final Map<String, (Failure, String)> failures = <String, (Failure, String)>{
    'a taken name': (
      ConflictFailure(message: AppStrings.auth.alreadyRegistered),
      AppStrings.auth.alreadyRegistered,
    ),
    'a reason from the server': (
      const ValidationFailure(serverMessage: 'must be a well-formed address'),
      'must be a well-formed address',
    ),
    'a lost connection': (const NetworkFailure(), StringsError.network),
  };
  failures.forEach((String name, (Failure, String) expected) {
    testWidgets('$name is explained', (WidgetTester tester) async {
      repository.answer = (_) async => Left(expected.$1);
      await open(tester);
      await submit(tester);
      await tester.pump();

      expect(bannerText(tester), expected.$2);
    });
  });
}
