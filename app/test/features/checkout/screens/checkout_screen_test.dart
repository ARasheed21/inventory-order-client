import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_cart_repository.dart';
import '../../../support/fake_order_repository.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeAuthRepository login;
  late FakeProductRepository shop;
  late FakeCartRepository cart;
  late FakeOrderRepository orders;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    shop = FakeProductRepository();
    cart = FakeCartRepository()..units.addAll(<int, int>{1: 3, 2: 2});
    orders = FakeOrderRepository(cart);
  });

  final Finder checkOut = find.byKey(const Key('checkOut'));
  final Finder placeOrder = find.byKey(const Key('placeOrder'));
  Finder field(String name) => find.byKey(Key('${name}Field'));

  Future<void> openCart(WidgetTester tester) async {
    await pumpApp(tester, login, products: shop, cart: cart, orders: orders);
    await openTab(tester, AppStrings.shell.cart);
  }

  Future<void> openCheckout(WidgetTester tester) async {
    await openCart(tester);
    await tester.tap(checkOut);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(field('recipientName'), 'Mona Ali');
    await tester.enterText(field('phone'), '0100 123 4567');
    await tester.enterText(field('street'), ' Tahrir 1 ');
    await tester.enterText(field('city'), 'Cairo');
    await tester.enterText(field('country'), 'eg');
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(placeOrder);
    await tester.pump();
    await tester.tap(placeOrder);
    await tester.pump();
  }

  testWidgets('orders the cart and opens the order', (
    WidgetTester tester,
  ) async {
    await openCheckout(tester);
    expect(find.textContaining('USD 7.00'), findsOneWidget);
    await fill(tester);
    await submit(tester);
    await tester.pumpAndSettle();

    expect(find.text('o-1'), findsOneWidget);
    expect(find.text('3 × Product 1'), findsOneWidget);
    expect(orders.address?.recipientName, 'Mona Ali');
    expect(orders.address?.phone, '01001234567');
    expect(orders.address?.street, 'Tahrir 1');
    expect(orders.address?.country, 'EG');
    expect(orders.address?.state, isNull);

    await openTab(tester, AppStrings.shell.cart);
    expect(find.text(AppStrings.cart.empty), findsOneWidget);
    expect(placeOrder, findsNothing);

    // The next cart starts with the cart too, not with the last form.
    await openTab(tester, AppStrings.shell.shop);
    cart.units[1] = 1;
    await openTab(tester, AppStrings.shell.cart);
    expect(checkOut, findsOneWidget);
  });

  testWidgets('checks the address before sending it', (
    WidgetTester tester,
  ) async {
    await openCheckout(tester);
    await tester.enterText(field('phone'), '0100');
    await tester.enterText(field('country'), 'Egypt');
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.checkout.required), findsNWidgets(3));
    expect(find.text(AppStrings.checkout.phoneInvalid), findsOneWidget);
    expect(find.text(AppStrings.checkout.countryInvalid), findsOneWidget);
    expect(orders.calls, isEmpty);
  });

  testWidgets('waits for the server and sends one order', (
    WidgetTester tester,
  ) async {
    orders.gate = Completer<void>();
    await openCheckout(tester);
    await fill(tester);
    await submit(tester);
    expect(isEnabled(tester, placeOrder), isFalse);
    expect(find.byKey(const Key('orderStatus')), findsNothing);
    expect(orders.calls, <String>['checkout']);

    orders.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('o-1'), findsOneWidget);
  });

  testWidgets('opens the order also when the page was left', (
    WidgetTester tester,
  ) async {
    orders.gate = Completer<void>();
    await openCheckout(tester);
    await fill(tester);
    await submit(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));
    orders.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('o-1'), findsOneWidget);
  });

  testWidgets('a failure keeps the address and can be tried again', (
    WidgetTester tester,
  ) async {
    orders.changeRefusal = const NetworkFailure();
    await openCheckout(tester);
    await fill(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(bannerText(tester), StringsError.network);
    expect(find.text('Cairo'), findsOneWidget);

    orders.changeRefusal = null;
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('o-1'), findsOneWidget);
  });

  testWidgets('shows the reason for a refused address', (
    WidgetTester tester,
  ) async {
    orders.changeRefusal = const ValidationFailure(serverMessage: 'No PO box');
    await openCheckout(tester);
    await fill(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(bannerText(tester), 'No PO box');
  });

  testWidgets('leads back to the cart when something sold out', (
    WidgetTester tester,
  ) async {
    await openCheckout(tester);
    await fill(tester);
    orders.changeRefusal = const ConflictFailure();
    shop.products = <Product>[productOf(1, available: 0), productOf(2)];
    await submit(tester);
    await tester.pumpAndSettle();
    expect(bannerText(tester), AppStrings.checkout.unavailable);
    await tester.tap(find.text(AppStrings.checkout.backToCart));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
    expect(isOn(tester, checkOut), isFalse);
  });

  testWidgets('the cart says why it cannot be ordered', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[productOf(1, available: 1), productOf(2)];
    await openCart(tester);
    expect(isOn(tester, checkOut), isFalse);
    expect(find.text(AppStrings.checkout.unavailable), findsOneWidget);
  });

  testWidgets('says nothing about the order to the next customer', (
    WidgetTester tester,
  ) async {
    orders.gate = Completer<void>();
    await openCheckout(tester);
    await fill(tester);
    await submit(tester);
    await login.logout();
    await tester.pump(const Duration(seconds: 1));
    orders.gate!.complete();
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await openCheckout(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text(AppStrings.checkout.required).hitTestable(),
      findsAtLeast(1),
      reason: 'the first mistake comes into view',
    );
  });
}
