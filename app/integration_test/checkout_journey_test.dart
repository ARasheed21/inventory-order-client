/// Checkout and payment on a device against the real backend: PRD stories 21
/// to 27. The backend needs its `dev,local` profiles and the sample products,
/// see `app/tool/e2e.sh`.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('order, pay and cancel', (WidgetTester tester) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, find.text(AppStrings.auth.goToRegister));
    // A new customer, whose cart is empty.
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, 'e2e${DateTime.now().millisecondsSinceEpoch}o');
    await waitFor(tester, productSearch);

    // Stories 21 to 23.
    final String paidElsewhere = await _order(tester);
    expect(find.text('1 × Desk Lamp'), findsOneWidget);
    expect(find.byKey(const Key('timeLeft')), findsOneWidget);
    expect(await _stored(paidElsewhere), OrderStatus.pending);

    // Paid on another device: only a live message tells this one. Gives the
    // connection a moment, as it opens after the page.
    await tester.pump(const Duration(seconds: 2));
    (await getIt<OrderRepository>().pay(
      paidElsewhere,
    )).getOrElse((Failure f) => fail('The payment failed: $f'));
    await waitFor(tester, find.text(AppStrings.orders.thanks));
    expect(find.byKey(const Key('payOrder')), findsNothing);

    // Story 24.
    final String paidHere = await _order(tester);
    expect(paidHere, isNot(paidElsewhere));
    await tap(tester, find.byKey(const Key('payOrder')));
    await waitFor(tester, find.text(AppStrings.orders.thanks));
    expect(await _stored(paidHere), OrderStatus.paid);

    // Story 25.
    final String cancelled = await _order(tester);
    await tap(tester, find.byKey(const Key('cancelOrder')));
    await waitFor(tester, find.text(AppStrings.orders.cancelQuestion));
    await tap(tester, find.byKey(const Key('confirmCancel')));
    await waitFor(tester, find.text(AppStrings.orders.cancelled));
    expect(await _stored(cancelled), OrderStatus.cancelled);

    // Ordering has emptied the cart.
    await _openTab(tester, AppStrings.shell.cart);
    await waitFor(tester, find.text(AppStrings.cart.empty));
  });
}

/// Puts one lamp into the cart and orders it. Returns the order number.
Future<String> _order(WidgetTester tester) async {
  await _openTab(tester, AppStrings.shell.shop);
  final Finder add = find.byKey(const Key('addToCart'));
  if (productSearch.hitTestable().evaluate().isNotEmpty) {
    await tap(tester, productSearch);
    await tester.enterText(productSearch, 'Desk Lamp');
    final Finder tile = find.widgetWithText(ListTile, 'Desk Lamp');
    await waitFor(tester, tile);
    await tap(tester, tile);
  }
  await waitFor(tester, add);
  await tap(tester, add);
  await waitFor(tester, find.text(AppStrings.cart.inCart(1)));

  await _openTab(tester, AppStrings.shell.cart);
  await waitFor(tester, find.byKey(const Key('checkOut')));
  await tap(tester, find.byKey(const Key('checkOut')));
  await waitFor(tester, find.byKey(const Key('streetField')));
  for (final (String field, String text) in <(String, String)>[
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

Future<OrderStatus> _stored(String id) async =>
    (await getIt<OrderRepository>().fetch(
      id,
    )).getOrElse((Failure f) => fail('The order did not load: $f')).status;

Future<void> _openTab(WidgetTester tester, String tab) async {
  await tap(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pump(const Duration(milliseconds: 600));
}
