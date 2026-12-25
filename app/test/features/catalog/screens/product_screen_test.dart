import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_product_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeProductRepository shop;
  late FakeAuthRepository login;

  setUp(() {
    shop = FakeProductRepository();
    login = FakeAuthRepository(stored: sessionOf('alice'));
  });

  Future<void> openProduct1(WidgetTester tester) async {
    await pumpApp(tester, login, products: shop);
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
  }

  Finder onPage(String text) => find.descendant(
    of: find.widgetWithText(Scaffold, AppStrings.shop.productTitle).last,
    matching: find.text(text),
  );

  Future<void> logInAgain(WidgetTester tester) async {
    await tester.enterText(usernameField, 'alice');
    await tester.enterText(passwordField, 'pw');
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
  }

  testWidgets('shows everything a customer needs to decide', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    for (final String text in <String>[
      'Product 1',
      'USD 1.00',
      'About product 1',
      'Lighting',
      '5 available',
    ]) {
      expect(onPage(text), findsOneWidget);
    }
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
  });

  testWidgets('shows that it sold out since the list was loaded', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, login, products: shop);
    shop.products = <Product>[productOf(1, available: 0)];
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage(AppStrings.shop.outOfStock), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.shop.outOfStock), findsOneWidget);
  });

  testWidgets('without a connection it shows what the list knew', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, login, products: shop);
    shop.failure = const NetworkFailure();
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage('USD 1.00'), findsOneWidget);
    expect(onPage(AppStrings.common.staleData), findsOneWidget);

    shop.failure = null;
    await tester.fling(
      find.byType(RefreshIndicator).last,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.common.staleData), findsNothing);
  });

  testWidgets('says when the product is gone', (WidgetTester tester) async {
    await pumpApp(tester, login, products: shop);
    shop.products = <Product>[];
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(onPage(StringsError.notFound), findsOneWidget);
    expect(onPage('USD 1.00'), findsNothing);
  });

  testWidgets('a login that expired comes back to the product', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    login.expire();
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(bannerText(tester), AppStrings.auth.sessionExpired);

    await logInAgain(tester);
    expect(onPage('About product 1'), findsOneWidget);
  });

  testWidgets('a staff account does not get to the product', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    login
      ..answer = (String name) async {
        return Right(sessionOf(name, role: Role.warehouse));
      }
      ..expire();
    await tester.pumpAndSettle();
    await logInAgain(tester);
    expect(find.text(AppStrings.account.staffTitle), findsOneWidget);
  });

  testWidgets('after signing out the next login starts in the shop', (
    WidgetTester tester,
  ) async {
    await openProduct1(tester);
    await login.logout();
    await tester.pumpAndSettle();
    await logInAgain(tester);
    expect(productSearch, findsOneWidget);
    expect(find.text('About product 1'), findsNothing);
  });
}
