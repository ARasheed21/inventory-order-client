/// The whole way of a customer on a device against the real backend: register,
/// browse, add to the cart, order and pay. Then the same phone without a
/// connection. The backend needs its `dev,local` profiles and the sample
/// products, see `app/tool/e2e.sh`.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventory_app/features/catalog/widgets/product_tile.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('from registering to a paid order, and offline afterwards', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);

    await waitFor(tester, find.text(AppStrings.auth.goToRegister));
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, 'e2e${DateTime.now().millisecondsSinceEpoch}w');
    await waitFor(tester, productSearch);

    // Browse: one category, and everything again.
    final Finder lamp = find.widgetWithText(ProductTile, 'Desk Lamp');
    final Finder lighting = find.widgetWithText(ChoiceChip, 'Lighting');
    await waitFor(tester, lighting);
    await tap(tester, lighting);
    await waitFor(tester, lamp);
    await tap(
      tester,
      find.widgetWithText(ChoiceChip, AppStrings.shop.allCategories),
    );

    // Search, open the product, add it, check out and pay.
    final String id = await orderALamp(tester);
    expect(find.text('1 × Desk Lamp'), findsOneWidget);
    await tap(tester, find.byKey(const Key('payOrder')));
    await waitFor(tester, find.text(AppStrings.orders.thanks));

    // The same phone in a tunnel.
    await startApp(tester, offline: true);
    final Finder outdated = find.text(AppStrings.common.staleData);
    await waitFor(tester, outdated.hitTestable());
    await tap(tester, productSearch);
    await tester.enterText(productSearch, 'desk lamp');
    await waitFor(tester, lamp);
    await tap(tester, lamp);
    await waitFor(tester, find.byKey(const Key('addToCart')));
    await waitFor(tester, outdated.hitTestable());

    await openTab(tester, AppStrings.shell.orders);
    final Finder order = find.byKey(ValueKey<String>(id));
    await waitFor(tester, order);
    await waitFor(tester, outdated.hitTestable());
    expect(
      find.descendant(
        of: order,
        matching: find.text(AppStrings.orders.status(OrderStatus.paid)),
      ),
      findsOneWidget,
    );
    await tap(tester, order);
    await waitFor(tester, find.text('1 × Desk Lamp').hitTestable());

    // And back above ground: the login is still good.
    await startApp(tester);
    await waitFor(tester, productSearch);
    await waitFor(tester, find.byType(ProductTile));
    expect(outdated, findsNothing);

    // Signing out leaves nothing for the next one on this phone.
    final String owner = getIt<AuthRepository>().current!.userId;
    expect(await savedOnPhone.orders(owner), isNotEmpty);
    expect(await savedOnPhone.products(owner), isNotEmpty);
    await openAccount(tester);
    await waitFor(tester, signOutButton);
    await tap(tester, signOutButton);
    await waitFor(tester, loginButton);
    expect(await savedOnPhone.orders(owner), isEmpty);
    expect(await savedOnPhone.products(owner), isEmpty);
    await startApp(tester, offline: true);
    await waitFor(tester, loginButton);
  });
}
