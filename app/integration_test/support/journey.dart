/// Steps shared by the journeys on a device against the real backend.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/app_env.dart';
import 'package:inventory_app/config/credential_store.dart';
import 'package:inventory_app/config/saved_data.dart';
import 'package:inventory_app/features/catalog/widgets/product_tile.dart';
import 'package:inventory_app/main.dart';

const String password = 'Secr3tPwd1';

final CredentialStore storage = FlutterSecureCredentialStore();

SavedDatabase? _saved;

/// What the running app keeps on the phone, also of those who logged out.
SavedDatabase get savedOnPhone => _saved!;

/// Starts the app as after a cold start: only the secure storage and the
/// database are left. When [offline], nothing answers at the server's address.
Future<void> startApp(WidgetTester tester, {bool offline = false}) async {
  await tester.pumpWidget(const SizedBox());
  await getIt.reset();
  await _saved?.close();
  await configureCore(
    config: offline ? _nobodyThere() : AppEnv.load(),
    credentialStore: storage,
    savedData: _saved = openSavedData(),
  );
  await tester.pumpWidget(const ProviderScope(child: InventoryApp()));
}

EnvironmentConfig _nobodyThere() => EnvironmentConfig.fromEnvironment(
  lookup: const <String, String>{
    'API_BASE_URL': 'http://127.0.0.1:1/api',
    'WS_URL': 'ws://127.0.0.1:1/api/ws/websocket',
    'APP_ENV': 'dev',
  },
);

final Finder productSearch = find.byKey(const Key('productSearch'));
final Finder usernameField = find.byKey(const Key('usernameField'));
final Finder emailField = find.byKey(const Key('emailField'));
final Finder passwordField = find.byKey(const Key('passwordField'));
final Finder loginButton = find.byKey(const Key('loginButton'));
final Finder registerButton = find.byKey(const Key('registerButton'));
final Finder signOutButton = find.byKey(const Key('signOutButton'));

/// Pumps until [finder] matches; real requests take real time.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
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
Future<void> tap(WidgetTester tester, Finder target) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.ensureVisible(target);
  // Without a new frame, the tap would go to where the target was before.
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(target);
  await tester.pump();
}

Future<void> register(WidgetTester tester, String username) async {
  await tester.enterText(usernameField, username);
  await tester.enterText(emailField, '$username@example.com');
  await tester.enterText(passwordField, password);
  await tap(tester, registerButton);
}

Future<void> logIn(WidgetTester tester, String username, String pw) async {
  await tester.enterText(usernameField, username);
  await tester.enterText(passwordField, pw);
  await tap(tester, loginButton);
}

Future<void> openAccount(WidgetTester tester) => tap(
  tester,
  find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(AppStrings.shell.account),
  ),
);

/// Puts one lamp into the cart and orders it. Returns the order number.
Future<String> orderALamp(WidgetTester tester) async {
  await openTab(tester, AppStrings.shell.shop);
  final Finder add = find.byKey(const Key('addToCart'));
  if (productSearch.hitTestable().evaluate().isNotEmpty) {
    await tap(tester, productSearch);
    await tester.enterText(productSearch, 'Desk Lamp');
    final Finder tile = find.widgetWithText(ProductTile, 'Desk Lamp');
    await waitFor(tester, tile);
    await tap(tester, tile);
  }
  await waitFor(tester, add);
  await tap(tester, add);
  await waitFor(tester, find.text(AppStrings.cart.inCart(1)));

  await openTab(tester, AppStrings.shell.cart);
  await waitFor(tester, find.byKey(const Key('checkOut')));
  await tap(tester, find.byKey(const Key('checkOut')));
  await waitFor(tester, find.byKey(const Key('streetField')));
  for (final (String field, String text) in <(String, String)>[
    ('recipientName', 'Mona Ali'),
    ('phone', '0100 123 4567'),
    ('street', 'Tahrir 1'),
    ('city', 'Cairo'),
    ('country', 'eg'),
  ]) {
    final Finder target = find.byKey(Key('${field}Field'));
    await tap(tester, target);
    await tester.enterText(target, text);
  }
  await tap(tester, find.byKey(const Key('placeOrder')));
  await waitFor(tester, find.text(AppStrings.orders.reserved));
  return (await getIt<OrderRepository>().newestUnpaid())
      .getOrElse((Failure f) => fail('The orders did not load: $f'))!
      .id;
}

Future<void> openTab(WidgetTester tester, String tab) async {
  await tap(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pump(const Duration(milliseconds: 600));
}
