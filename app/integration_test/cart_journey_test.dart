/// The cart on a device against the real backend: PRD stories 15 to 20. The
/// backend needs its `dev,local` profiles and the sample products, see
/// `app/tool/e2e.sh`.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventory_app/features/catalog/widgets/product_tile.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('add, change and remove products', (WidgetTester tester) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, find.text(AppStrings.auth.goToRegister));
    // A new customer, whose cart is empty.
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, 'e2e${DateTime.now().millisecondsSinceEpoch}c');
    await waitFor(tester, productSearch);

    // Story 15: two lamps, and one scale, which is the last one.
    await _open(tester, 'Desk Lamp');
    await tap(tester, find.byTooltip(AppStrings.cart.more('Desk Lamp')));
    await tap(tester, _addButton);
    await waitFor(tester, find.text(AppStrings.cart.inCart(2)));
    await tap(tester, find.byType(BackButton));
    await waitFor(tester, productSearch);
    await _open(tester, 'Kitchen Scale');
    await tap(tester, _addButton);
    await waitFor(tester, find.text(AppStrings.cart.allInCart));

    // Stories 16 and 19.
    await _openCart(tester);
    await waitFor(tester, find.text('USD 90.00'));
    await waitFor(tester, _total('USD 108.90'));

    // Story 17, with quick taps.
    final Finder more = find.byTooltip(AppStrings.cart.more('Desk Lamp'));
    await tester.tap(more);
    await tester.pump();
    await tester.tap(more);
    await tester.pump();
    expect(_total('USD 198.90'), findsOneWidget);

    // Story 18.
    await tap(tester, find.byTooltip(AppStrings.cart.remove('Kitchen Scale')));
    expect(_total('USD 180.00'), findsOneWidget);

    // The server has the same cart, once all changes have arrived.
    await _untilStored(tester, <int>[4]);
    await startApp(tester);
    await waitFor(tester, productSearch);
    await _openCart(tester);
    await waitFor(tester, _total('USD 180.00'));
    expect(find.text('Kitchen Scale'), findsNothing);
    expect(find.text(AppStrings.common.staleData), findsNothing);
  });
}

final Finder _addButton = find.byKey(const Key('addToCart'));

Finder _total(String text) => find.descendant(
  of: find.byKey(const Key('cartTotal')),
  matching: find.text(text),
);

Future<void> _open(WidgetTester tester, String product) async {
  // `enterText` alone does not focus a field again that it used before.
  await tap(tester, productSearch);
  await tester.enterText(productSearch, product);
  final Finder tile = find.widgetWithText(ProductTile, product);
  await waitFor(tester, tile);
  await tap(tester, tile);
  await waitFor(tester, _addButton);
}

/// Waits until the server's cart holds exactly these [quantities].
Future<void> _untilStored(WidgetTester tester, List<int> quantities) async {
  final DateTime end = DateTime.now().add(const Duration(seconds: 30));
  while (true) {
    final List<int> stored = (await getIt<CartRepository>().items()).fold(
      (Failure failure) => fail('The cart did not load: $failure'),
      (List<CartItem> items) => <int>[
        for (final CartItem item in items) item.quantity,
      ],
    );
    if ('$stored' == '$quantities') return;
    if (DateTime.now().isAfter(end)) fail('The server still has $stored');
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openCart(WidgetTester tester) => tap(
  tester,
  find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(AppStrings.shell.cart),
  ),
);
