import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('without a session the app opens the login page', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(loginButton, findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a restart with a stored session opens the shop', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository(stored: sessionOf('alice')));

    expect(find.text(AppStrings.shell.shopComing), findsOneWidget);
    expect(loginButton, findsNothing);
  });

  testWidgets('the bottom navigation opens each tab', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository(stored: sessionOf('alice')));

    Future<void> open(String tab) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(AppStrings.shell.cart);
    expect(find.text(AppStrings.shell.cartComing), findsOneWidget);
    await open(AppStrings.shell.orders);
    expect(find.text(AppStrings.shell.ordersComing), findsOneWidget);
    await open(AppStrings.shell.account);
    expect(signOutButton, findsOneWidget);
    await open(AppStrings.shell.shop);
    expect(find.text(AppStrings.shell.shopComing), findsOneWidget);
  });

  testWidgets('signing out opens the login page without an expired note', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repository = FakeAuthRepository(
      stored: sessionOf('alice'),
    );
    await pumpApp(tester, repository);
    await tester.tap(find.text(AppStrings.shell.account));
    await tester.pumpAndSettle();

    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    expect(repository.current, isNull);
    expect(loginButton, findsOneWidget);
    expect(banner, findsNothing);
  });

  testWidgets('a refused refresh opens the login page and says why', (
    WidgetTester tester,
  ) async {
    final FakeAuthRepository repository = FakeAuthRepository(
      stored: sessionOf('alice'),
    );
    await pumpApp(tester, repository);

    repository.expire();
    await tester.pumpAndSettle();

    expect(loginButton, findsOneWidget);
    expect(bannerText(tester), AppStrings.auth.sessionExpired);
  });

  for (final Role role in <Role>[Role.warehouse, Role.admin]) {
    testWidgets('a ${role.name} account sees only the staff notice', (
      WidgetTester tester,
    ) async {
      final FakeAuthRepository repository = FakeAuthRepository()
        ..answer = (String username) async =>
            Right(sessionOf(username, role: role));
      await pumpApp(tester, repository);
      await tester.enterText(usernameField, 'wendy');
      await tester.enterText(passwordField, 'pw');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.account.staffTitle), findsOneWidget);
      expect(find.text(AppStrings.account.staffBody('wendy')), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(signOutButton);
      await tester.pumpAndSettle();
      expect(loginButton, findsOneWidget);
    });
  }
}
