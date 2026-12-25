/// The account journey on a device against the real backend: PRD stories 1 to
/// 7. The backend must run with its `dev,local` profiles, which create the
/// demo accounts. Start with `app/tool/e2e.sh`, or see the README.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('register, restart, profile, renew, log out and log in', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    final String username = 'e2e${DateTime.now().millisecondsSinceEpoch}';

    await startApp(tester);
    await waitFor(tester, find.text(AppStrings.auth.goToRegister));

    // Story 1: register, and be logged in at once.
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, username);
    await waitFor(tester, productSearch);

    // Story 4: still logged in after a restart.
    await startApp(tester);
    await waitFor(tester, productSearch);

    // Story 6: the profile.
    await openAccount(tester);
    await waitFor(tester, find.text('$username@example.com'));

    // Story 5: a login with a dead access token renews itself.
    final Session beforeRenewal = (await storage.load())!;
    await storage.save(beforeRenewal.copyWith(accessToken: 'expired'));
    await startApp(tester);
    await waitFor(tester, productSearch);
    await openAccount(tester);
    await waitFor(tester, find.text('$username@example.com'));
    final Session renewed = (await storage.load())!;
    expect(renewed.refreshToken, isNot(beforeRenewal.refreshToken));

    // Story 7: log out, also after a restart.
    await tap(tester, signOutButton);
    await waitFor(tester, loginButton);
    expect(await storage.load(), isNull);
    await startApp(tester);
    await waitFor(tester, loginButton);

    // Story 2: the name is taken now.
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, username);
    await waitFor(tester, find.text(AppStrings.auth.alreadyRegistered));
    await tap(tester, find.text(AppStrings.auth.goToLogin));
    await waitFor(tester, loginButton);

    // Story 3: a wrong password is explained, the right one opens the shop.
    await logIn(tester, username, 'wrong');
    await waitFor(tester, find.text(AppStrings.auth.invalidCredentials));
    await logIn(tester, username, password);
    await waitFor(tester, productSearch);
  });

  testWidgets('the server ends the login when the customer logs out', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, loginButton);
    await logIn(tester, 'customer', 'customer');
    await waitFor(tester, productSearch);
    final Session session = (await storage.load())!;
    await getIt<AuthRepository>().logout();

    // A stolen copy of the stored login is worth nothing afterwards.
    await storage.save(session.copyWith(accessToken: 'expired'));
    await startApp(tester);
    await waitFor(tester, find.text(AppStrings.auth.sessionExpired));
    expect(await storage.load(), isNull);
  });

  testWidgets('a staff account is told that this app is for customers', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, loginButton);
    await logIn(tester, 'warehouse', 'warehouse');
    await waitFor(tester, find.text(AppStrings.account.staffTitle));
    await tap(tester, signOutButton);
    await waitFor(tester, loginButton);
  });

  testWidgets('too many wrong passwords start the countdown', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    // The server counts per name, so this one is only used here.
    final String username = 'e2e${DateTime.now().millisecondsSinceEpoch}x';
    await startApp(tester);
    await waitFor(tester, loginButton);
    final Finder countdown = find.textContaining('Too many attempts');
    for (int i = 0; i < 10 && countdown.evaluate().isEmpty; i++) {
      await logIn(tester, username, 'wrong');
      await waitFor(tester, find.byKey(const Key('banner')));
    }
    expect(countdown, findsOneWidget);
  });
}
