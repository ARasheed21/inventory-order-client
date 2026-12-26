import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_cart_repository.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeProductRepository shop;
  late FakeCartRepository cart;
  late FakeAuthRepository login;

  setUp(() {
    shop = FakeProductRepository();
    cart = FakeCartRepository();
    login = FakeAuthRepository(stored: sessionOf('alice'));
  });

  final Finder addButton = find.byKey(const Key('addToCart'));

  Future<void> openProduct1(WidgetTester tester) async {
    await pumpApp(tester, login, products: shop, cart: cart);
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    // The photo takes up to half of the screen.
    if (addButton.evaluate().isNotEmpty) {
      await tester.ensureVisible(addButton);
      await tester.pumpAndSettle();
    }
  }

  Future<void> more(WidgetTester tester) async {
    await tester.tap(find.byTooltip(AppStrings.cart.more('Product 1')));
    await tester.pump();
  }

  testWidgets('adds the chosen quantity and leads to the cart', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    await more(tester);
    await more(tester);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(cart.units, <int, int>{1: 3});
    expect(find.text(AppStrings.cart.inCart(3)), findsOneWidget);
    expect(find.text(AppStrings.cart.added('Product 1')), findsOneWidget);

    await tester.tap(find.text(AppStrings.cart.view));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cartTotal')), findsOneWidget);
    expect(cart.loads, 2, reason: 'other products may have changed');
  });

  testWidgets('its message does not cover the way to check out', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    await openTab(tester, AppStrings.shell.cart);
    expect(find.byKey(const Key('checkOut')).hitTestable(), findsOneWidget);
  });

  testWidgets('adds once while the server has not answered', (
    WidgetTester tester,
  ) async {
    cart.gate = Completer<void>();
    await openProduct1(tester);
    await tester.tap(addButton);
    await tester.pump();
    expect(isEnabled(tester, addButton), isFalse);
    expect(
      find.descendant(
        of: addButton,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );

    await more(tester);
    expect(find.text('1'), findsOneWidget, reason: 'the quantity is off too');

    cart.gate!.complete();
    await tester.pumpAndSettle();
    expect(isEnabled(tester, addButton), isTrue);
    expect(cart.units, <int, int>{1: 1});
  });

  testWidgets('counts what is in the cart towards the limit', (
    WidgetTester tester,
  ) async {
    cart.units[1] = 3;
    await openProduct1(tester);
    expect(find.text(AppStrings.cart.inCart(3)), findsOneWidget);
    await more(tester);
    await more(tester);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(cart.units[1], 5);
    expect(find.text(AppStrings.cart.allInCart), findsOneWidget);
    expect(isEnabled(tester, addButton), isFalse);
  });

  testWidgets('says why adding failed', (WidgetTester tester) async {
    await openProduct1(tester);
    cart.changeRefusal = const NotFoundFailure();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.text(StringsError.notFound), findsOneWidget);
    expect(isEnabled(tester, addButton), isTrue);
  });

  testWidgets('says so too when the page was left in the meantime', (
    WidgetTester tester,
  ) async {
    cart
      ..gate = Completer<void>()
      ..changeRefusal = const ServerFailure();
    await openProduct1(tester);
    await tester.tap(addButton);
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));
    cart.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(StringsError.server), findsOneWidget);
  });

  testWidgets('says nothing to someone who logged out in the meantime', (
    WidgetTester tester,
  ) async {
    cart.gate = Completer<void>();
    await openProduct1(tester);
    await tester.tap(addButton);
    await tester.pump();
    await login.logout();
    cart.gate!.complete();
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says nothing when the customer logged in again meanwhile', (
    WidgetTester tester,
  ) async {
    cart.gate = Completer<void>();
    await openProduct1(tester);
    await tester.tap(addButton);
    await tester.pump();
    await login.logout();
    await tester.pumpAndSettle();
    await tester.enterText(usernameField, 'alice');
    await tester.enterText(passwordField, 'pw');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
    cart.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 560)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    cart.units[1] = 2;
    await openProduct1(tester);
    expect(tester.takeException(), isNull);
    expect(addButton, findsOneWidget);
  });

  testWidgets('offers nothing when the product is sold out', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[productOf(1, available: 0)];
    await openProduct1(tester);
    expect(addButton, findsNothing);
  });
}
