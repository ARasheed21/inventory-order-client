import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/widgets/product_photo.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_cart_repository.dart';
import '../../../support/fake_photo_cache.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeProductRepository shop;
  late FakeCartRepository cart;
  late FakeAuthRepository login;
  late FakePhotoCache photos;

  setUp(() {
    shop = FakeProductRepository();
    cart = FakeCartRepository();
    photos = FakePhotoCache();
    login = FakeAuthRepository(stored: sessionOf('alice'));
  });

  Future<void> openCart(WidgetTester tester) async {
    await pumpApp(tester, login, products: shop, cart: cart, photos: photos);
    await openTab(tester, AppStrings.shell.cart);
  }

  Finder inLine(int n, Finder finder) => find.descendant(
    of: find.byKey(ValueKey<String>('i-$n')),
    matching: finder,
  );

  Future<void> press(WidgetTester tester, int n, String tooltip) async {
    await tester.tap(inLine(n, find.byTooltip(tooltip)));
    await tester.pump();
  }

  bool canPress(WidgetTester tester, int n, String tooltip) =>
      tester
          .widget<IconButton>(
            find.ancestor(
              of: inLine(n, find.byTooltip(tooltip)),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed !=
      null;

  Finder total(String text) => find.descendant(
    of: find.byKey(const Key('cartTotal')),
    matching: find.text(text),
  );

  String more(int n) =>
      AppStrings.cart.more(n == 9 ? AppStrings.cart.gone : 'Product $n');
  String fewer(int n) =>
      AppStrings.cart.fewer(n == 9 ? AppStrings.cart.gone : 'Product $n');

  testWidgets('shows items, line totals and the total', (
    WidgetTester tester,
  ) async {
    cart.units.addAll(<int, int>{1: 3, 2: 2});
    await openCart(tester);

    expect(inLine(1, find.text('Product 1')), findsOneWidget);
    expect(inLine(1, find.text('USD 1.00 each')), findsOneWidget);
    expect(inLine(1, find.text('3')), findsOneWidget);
    expect(inLine(1, find.text('USD 3.00')), findsOneWidget);
    expect(inLine(2, find.text('USD 4.00')), findsOneWidget);
    expect(total('USD 7.00'), findsOneWidget);
    expect(find.text(AppStrings.cart.totalIncomplete), findsNothing);
  });

  testWidgets('shows the small photo of each product', (
    WidgetTester tester,
  ) async {
    photos.add(1);
    shop.products = <Product>[
      productOf(1, images: <int>[1]),
    ];
    cart.units.addAll(<int, int>{1: 1, 9: 1});
    await openCart(tester);
    await loadPhotos(tester);
    expect(photos.asked, everyElement('https://shop/1/small'));
    expect(photoWidths(tester, inLine(1, find.byType(ProductPhoto))), <int>[
      (56 * tester.view.devicePixelRatio).ceil(),
    ]);
    // The product that is gone
    expect(inLine(9, find.byIcon(Icons.image_outlined)), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    cart.units.addAll(<int, int>{1: 12, 2: 1});
    await openCart(tester);
    expect(inLine(1, find.byType(ProductPhoto)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty cart leads to the shop', (WidgetTester tester) async {
    await openCart(tester);
    expect(find.text(AppStrings.cart.empty), findsOneWidget);
    expect(find.byKey(const Key('cartTotal')), findsNothing);

    await tester.tap(find.text(AppStrings.cart.goToShop));
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
  });

  testWidgets('a cart that does not load can be tried again', (
    WidgetTester tester,
  ) async {
    cart
      ..units[1] = 1
      ..refusal = const NetworkFailure();
    await openCart(tester);
    expect(find.text(StringsError.network), findsOneWidget);

    cart.refusal = null;
    await tester.tap(find.text(AppStrings.common.retry));
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('a new quantity shows before the server answers', (
    WidgetTester tester,
  ) async {
    cart
      ..units[1] = 1
      ..gate = Completer<void>();
    await openCart(tester);
    await press(tester, 1, more(1));
    expect(total('USD 2.00'), findsOneWidget);
    expect(cart.units[1], 1);

    cart.gate!.complete();
    await tester.pumpAndSettle();
    expect(cart.units[1], 2);
    await press(tester, 1, fewer(1));
    await tester.pumpAndSettle();
    expect(cart.units[1], 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a refused quantity goes back and says why', (
    WidgetTester tester,
  ) async {
    cart
      ..units[1] = 1
      ..changeRefusal = const ServerFailure();
    await openCart(tester);
    await press(tester, 1, more(1));
    await tester.pumpAndSettle();
    expect(total('USD 1.00'), findsOneWidget);
    expect(find.text(StringsError.server), findsOneWidget);
  });

  testWidgets('offers no more than there are and no less than one', (
    WidgetTester tester,
  ) async {
    cart.units.addAll(<int, int>{1: 5, 2: 1});
    await openCart(tester);
    expect(canPress(tester, 1, more(1)), isFalse);
    expect(canPress(tester, 1, fewer(1)), isTrue);
    expect(canPress(tester, 2, more(2)), isTrue);
    expect(canPress(tester, 2, fewer(2)), isFalse);
  });

  testWidgets('removes an item', (WidgetTester tester) async {
    cart.units.addAll(<int, int>{1: 1, 2: 1});
    await openCart(tester);
    await press(tester, 1, AppStrings.cart.remove('Product 1'));
    expect(find.text('Product 1'), findsNothing);
    expect(total('USD 2.00'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(cart.units.keys, <int>[2]);
  });

  testWidgets('says when fewer units are left, and goes to those', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[productOf(1, available: 2)];
    cart.units[1] = 5;
    await openCart(tester);
    expect(find.text(AppStrings.cart.limit(2)), findsOneWidget);
    await press(tester, 1, fewer(1));
    await tester.pumpAndSettle();
    expect(cart.units[1], 2);
    expect(find.text(AppStrings.cart.limit(2)), findsNothing);
  });

  testWidgets('what is sold out or gone can only be removed', (
    WidgetTester tester,
  ) async {
    shop.products = <Product>[productOf(1, available: 0)];
    cart.units.addAll(<int, int>{1: 2, 9: 1});
    await openCart(tester);
    expect(inLine(1, find.text(AppStrings.shop.outOfStock)), findsOneWidget);
    expect(inLine(9, find.text(AppStrings.cart.gone)), findsOneWidget);
    for (final int n in <int>[1, 9]) {
      expect(canPress(tester, n, more(n)), isFalse);
      expect(canPress(tester, n, fewer(n)), isFalse);
    }
    expect(find.text(AppStrings.cart.totalIncomplete), findsOneWidget);

    await press(tester, 9, AppStrings.cart.remove(AppStrings.cart.gone));
    await tester.pumpAndSettle();
    expect(cart.units.keys, <int>[1]);
    expect(find.text(AppStrings.cart.totalIncomplete), findsNothing);
  });

  testWidgets('opening the tab again loads prices and stock again', (
    WidgetTester tester,
  ) async {
    cart.units[1] = 1;
    await openCart(tester);
    expect(cart.loads, 1);
    await openTab(tester, AppStrings.shell.shop);
    shop.products = <Product>[productOf(1, available: 0)];
    await openTab(tester, AppStrings.shell.cart);
    expect(cart.loads, 2);
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the cart and marks it', (
    WidgetTester tester,
  ) async {
    cart.units[1] = 1;
    await openCart(tester);
    cart.refusal = const NetworkFailure();
    await tester.fling(find.text('Product 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(find.text(StringsError.network), findsOneWidget);
  });

  testWidgets('the next customer gets their own cart', (
    WidgetTester tester,
  ) async {
    cart.units[1] = 1;
    await openCart(tester);
    await login.logout();
    await tester.pumpAndSettle();
    cart.units
      ..clear()
      ..[2] = 1;
    await tester.enterText(usernameField, 'bob');
    await tester.enterText(passwordField, 'pw');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    await openTab(tester, AppStrings.shell.cart);
    expect(find.text('Product 1'), findsNothing);
    expect(find.text('Product 2'), findsOneWidget);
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
    cart.units.addAll(<int, int>{1: 3, 9: 2});
    await openCart(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Product 1'), findsOneWidget);
  });
}
