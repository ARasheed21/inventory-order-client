/// The catalog on a device against the real backend: PRD stories 8 to 14.
/// The backend needs its `dev,local` profiles and the sample products, see
/// `app/tool/e2e.sh`.
library;

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventory_app/features/catalog/widgets/product_gallery.dart';
import 'package:inventory_app/features/catalog/widgets/product_tile.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('scroll, search, filter and open products', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, loginButton);
    await logIn(tester, 'customer', 'customer');

    // Stories 8 and 9: the last product is on a later page.
    await waitFor(tester, find.byType(ProductTile));
    await waitFor(tester, _loadedPhoto);
    expect(find.text('Wool Blanket'), findsNothing);
    await _scrollTo(tester, find.text('Wool Blanket'));

    // Stories 10 and 13: found by a word of its description, and sold out.
    await tester.enterText(productSearch, 'vinyl');
    await waitFor(tester, find.text('Record Player'));
    expect(find.byType(ProductTile), findsOneWidget);
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
    await tap(tester, find.byTooltip(AppStrings.shop.clearSearch));

    // Story 11.
    await waitFor(tester, find.byType(ChoiceChip));
    await tap(tester, find.widgetWithText(ChoiceChip, 'Lighting'));
    await waitFor(tester, find.text('Desk Lamp'));
    expect(find.text('Bluetooth Speaker'), findsNothing);

    // Story 12.
    await tap(tester, find.text('Desk Lamp'));
    await waitFor(tester, find.text(AppStrings.shop.productTitle));
    await waitFor(tester, find.text('USD 45.00'));
    expect(find.textContaining('available'), findsOneWidget);
    expect(find.text(AppStrings.common.staleData), findsNothing);

    // Its photos: the first one comes from the server, and there are more.
    final Finder gallery = find.byType(ProductGallery);
    await waitFor(tester, find.descendant(of: gallery, matching: _loadedPhoto));
    await waitFor(tester, find.text('1 / 3'));
    await tester.drag(gallery, Offset(-0.7 * tester.getSize(gallery).width, 0));
    await waitFor(tester, find.text('2 / 3'));
  });
}

final Finder _loadedPhoto = find.byWidgetPredicate(
  (Widget widget) => widget is RawImage && widget.image != null,
);

/// Drags the product list up until [target] is on screen.
Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  final DateTime end = DateTime.now().add(const Duration(seconds: 60));
  while (target.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Never scrolled to $target');
    await tester.drag(find.byType(RefreshIndicator), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
