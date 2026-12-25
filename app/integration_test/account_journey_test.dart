/// The account journey on a device against the real backend: PRD stories 1 to
/// 7. The backend must run with its `dev,local` profiles, which create the
/// demo accounts. Start with `app/tool/e2e.sh`, or see the README.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventory_app/config/app_env.dart';
import 'package:inventory_app/config/credential_store.dart';
import 'package:inventory_app/main.dart';

const String _password = 'Secr3tPwd1';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final CredentialStore storage = FlutterSecureCredentialStore();

  /// Starts the app as after a cold start: only the secure storage is left.
  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await configureCore(config: AppEnv.load(), credentialStore: storage);
    await tester.pumpWidget(const ProviderScope(child: InventoryApp()));
  }

  testWidgets('register, restart, profile, renew, log out and log in', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    final String username = 'e2e${DateTime.now().millisecondsSinceEpoch}';

    await startApp(tester);
    await _waitFor(tester, find.text(AppStrings.auth.goToRegister));

    // Story 1: register, and be logged in at once.
    await _tap(tester, find.text(AppStrings.auth.goToRegister));
    await _waitFor(tester, _emailField);
    await _register(tester, username);
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));

    // Story 4: still logged in after a restart.
    await startApp(tester);
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));

    // Story 6: the profile.
    await _openAccount(tester);
    await _waitFor(tester, find.text('$username@example.com'));

    // Story 5: a login with a dead access token renews itself.
    final Session beforeRenewal = (await storage.load())!;
    await storage.save(beforeRenewal.copyWith(accessToken: 'expired'));
    await startApp(tester);
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));
    await _openAccount(tester);
    await _waitFor(tester, find.text('$username@example.com'));
    final Session renewed = (await storage.load())!;
    expect(renewed.refreshToken, isNot(beforeRenewal.refreshToken));

    // Story 7: log out, also after a restart.
    await _tap(tester, _signOutButton);
    await _waitFor(tester, _loginButton);
    expect(await storage.load(), isNull);
    await startApp(tester);
    await _waitFor(tester, _loginButton);

    // Story 2: the name is taken now.
    await _tap(tester, find.text(AppStrings.auth.goToRegister));
    await _waitFor(tester, _emailField);
    await _register(tester, username);
    await _waitFor(tester, find.text(AppStrings.auth.alreadyRegistered));
    await _tap(tester, find.text(AppStrings.auth.goToLogin));
    await _waitFor(tester, _loginButton);

    // Story 3: a wrong password is explained, the right one opens the shop.
    await _logIn(tester, username, 'wrong');
    await _waitFor(tester, find.text(AppStrings.auth.invalidCredentials));
    await _logIn(tester, username, _password);
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));
  });

  testWidgets('the server ends the login when the customer logs out', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await _waitFor(tester, _loginButton);
    await _logIn(tester, 'customer', 'customer');
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));
    final Session session = (await storage.load())!;
    await getIt<AuthRepository>().logout();

    // A stolen copy of the stored login is worth nothing afterwards.
    await storage.save(session.copyWith(accessToken: 'expired'));
    await startApp(tester);
    await _waitFor(tester, find.text(AppStrings.shell.shopComing));
    await _openAccount(tester);
    await _waitFor(tester, find.text(AppStrings.auth.sessionExpired));
    expect(await storage.load(), isNull);
  });

  testWidgets('a staff account is told that this app is for customers', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await _waitFor(tester, _loginButton);
    await _logIn(tester, 'warehouse', 'warehouse');
    await _waitFor(tester, find.text(AppStrings.account.staffTitle));
    await _tap(tester, _signOutButton);
    await _waitFor(tester, _loginButton);
  });

  testWidgets('too many wrong passwords start the countdown', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    // The server counts per name, so this one is only used here.
    final String username = 'e2e${DateTime.now().millisecondsSinceEpoch}x';
    await startApp(tester);
    await _waitFor(tester, _loginButton);
    final Finder countdown = find.textContaining('Too many attempts');
    for (int i = 0; i < 10 && countdown.evaluate().isEmpty; i++) {
      await _logIn(tester, username, 'wrong');
      await _waitFor(tester, find.byKey(const Key('banner')));
    }
    expect(countdown, findsOneWidget);
  });
}

final Finder _usernameField = find.byKey(const Key('usernameField'));
final Finder _emailField = find.byKey(const Key('emailField'));
final Finder _passwordField = find.byKey(const Key('passwordField'));
final Finder _loginButton = find.byKey(const Key('loginButton'));
final Finder _registerButton = find.byKey(const Key('registerButton'));
final Finder _signOutButton = find.byKey(const Key('signOutButton'));

/// Pumps until [finder] matches; real requests take real time.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final DateTime end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      final Iterable<String?> texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((Text t) => t.data);
      fail('Timed out waiting for $finder. On screen: ${texts.join(' | ')}');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Lets the page transition finish, so that taps reach the new page.
  await tester.pump(const Duration(milliseconds: 600));
}

/// Closes the keyboard first, because it can cover the target.
Future<void> _tap(WidgetTester tester, Finder target) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
}

Future<void> _register(WidgetTester tester, String username) async {
  await tester.enterText(_usernameField, username);
  await tester.enterText(_emailField, '$username@example.com');
  await tester.enterText(_passwordField, _password);
  await _tap(tester, _registerButton);
}

Future<void> _logIn(WidgetTester tester, String username, String pw) async {
  await tester.enterText(_usernameField, username);
  await tester.enterText(_passwordField, pw);
  await _tap(tester, _loginButton);
}

Future<void> _openAccount(WidgetTester tester) => _tap(
  tester,
  find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(AppStrings.shell.account),
  ),
);
