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

  Future<void> submit(WidgetTester tester) async {
    await tester.enterText(usernameField, ' alice ');
    await tester.enterText(passwordField, 'pw');
    await tester.tap(loginButton);
    await tester.pump();
  }

  void failWith(Failure failure) =>
      repository.answer = (_) async => Left(failure);

  testWidgets('a success opens the shop', (WidgetTester tester) async {
    await pumpApp(tester, repository);
    await submit(tester);
    await tester.pumpAndSettle();

    expect(repository.submitted, <String>['alice']);
    expect(find.text(AppStrings.shell.shopComing), findsOneWidget);
  });

  testWidgets('empty fields are not sent', (WidgetTester tester) async {
    await pumpApp(tester, repository);
    await tester.tap(loginButton);
    await tester.pump();

    expect(find.text(AppStrings.auth.requiredField), findsNWidgets(2));
    expect(repository.submitted, isEmpty);
  });

  testWidgets('the button is off and spins while waiting', (
    WidgetTester tester,
  ) async {
    final Completer<Either<Failure, Session>> answer =
        Completer<Either<Failure, Session>>();
    repository.answer = (_) => answer.future;
    await pumpApp(tester, repository);
    await submit(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(isEnabled(tester, loginButton), isFalse);

    answer.complete(const Left(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(isEnabled(tester, loginButton), isTrue);
  });

  testWidgets('a failure is explained, and the next try clears it', (
    WidgetTester tester,
  ) async {
    failWith(
      AuthenticationFailure(message: AppStrings.auth.invalidCredentials),
    );
    await pumpApp(tester, repository);
    await submit(tester);
    await tester.pump();
    expect(bannerText(tester), AppStrings.auth.invalidCredentials);

    final Completer<Either<Failure, Session>> answer =
        Completer<Either<Failure, Session>>();
    repository.answer = (_) => answer.future;
    await tester.tap(loginButton);
    await tester.pump();
    expect(banner, findsNothing);
    answer.complete(const Left(NetworkFailure()));
    await tester.pumpAndSettle();
  });

  testWidgets('too many attempts counts down with the button off', (
    WidgetTester tester,
  ) async {
    failWith(const RateLimitedFailure(retryAfter: Duration(seconds: 3)));
    await pumpApp(tester, repository);
    await submit(tester);
    await tester.pump();

    expect(bannerText(tester), AppStrings.auth.rateLimited(3));
    expect(isEnabled(tester, loginButton), isFalse);

    // The keyboard's done key must not get around the wait.
    await tester.tap(passwordField);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(repository.submitted, hasLength(1));

    // A screen reader hears the wait once, not every second.
    final Finder announced = find.bySemanticsLabel(
      AppStrings.auth.rateLimited(3),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(bannerText(tester), AppStrings.auth.rateLimited(2));
    expect(announced, findsOneWidget);

    // Leaving the page does not end the wait.
    await tester.tap(find.text(AppStrings.auth.goToRegister));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(AppStrings.auth.goToLogin));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(bannerText(tester), AppStrings.auth.rateLimited(1));
    expect(isEnabled(tester, loginButton), isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(banner, findsNothing);
    expect(isEnabled(tester, loginButton), isTrue);
  });
}
