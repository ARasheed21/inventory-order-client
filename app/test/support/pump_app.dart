import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/main.dart';

import 'fake_auth_repository.dart';
import 'fake_cart_repository.dart';
import 'fake_product_repository.dart';

final Finder usernameField = find.byKey(const Key('usernameField'));
final Finder emailField = find.byKey(const Key('emailField'));
final Finder passwordField = find.byKey(const Key('passwordField'));
final Finder loginButton = find.byKey(const Key('loginButton'));
final Finder registerButton = find.byKey(const Key('registerButton'));
final Finder signOutButton = find.byKey(const Key('signOutButton'));
final Finder productSearch = find.byKey(const Key('productSearch'));
final Finder banner = find.byKey(const Key('banner'));

/// Starts the whole app, with its real router and guards.
Future<void> pumpApp(
  WidgetTester tester,
  FakeAuthRepository repository, {
  FakeProductRepository? products,
  FakeCartRepository? cart,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(repository),
        productRepositoryProvider.overrideWithValue(
          products ?? FakeProductRepository(),
        ),
        cartRepositoryProvider.overrideWithValue(cart ?? FakeCartRepository()),
      ],
      child: const InventoryApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens a tab of the bottom navigation.
Future<void> openTab(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pumpAndSettle();
}

String bannerText(WidgetTester tester) => tester.widget<Text>(banner).data!;

/// Whether the submit button inside [button] can be tapped.
bool isEnabled(WidgetTester tester, Finder button) =>
    tester
        .widget<FilledButton>(
          find.descendant(
            of: button,
            // The button with an icon is a subclass.
            matching: find.bySubtype<FilledButton>(),
          ),
        )
        .onPressed !=
    null;
