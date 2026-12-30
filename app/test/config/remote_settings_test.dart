import 'dart:async';

import 'package:app_remote_settings_firebase/app_remote_settings_firebase.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/remote_settings.dart';
import 'package:inventory_app/config/router.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_cart_repository.dart';
import '../support/fake_order_repository.dart';
import '../support/fake_product_repository.dart';
import '../support/pump_app.dart';

void main() {
  late FixedRemoteSettings settings;
  late FakeAuthRepository login;
  late FakeCartRepository cart;
  late FakeOrderRepository orders;
  late FakePaymentSheet sheet;

  setUp(() {
    settings = FixedRemoteSettings();
    login = FakeAuthRepository(stored: sessionOf('alice'));
    cart = FakeCartRepository()..units.addAll(<int, int>{1: 3});
    orders = FakeOrderRepository(cart);
    sheet = FakePaymentSheet();
  });

  final Finder notice = find.byKey(const Key('shopNotice'));
  final Finder paused = find.byKey(const Key('paymentsPaused'));
  final Finder pay = find.byKey(const Key('payOrder'));
  final Finder placeOrder = find.byKey(const Key('placeOrder'));
  final Finder update = find.text(AppStrings.update.title);

  Future<void> open(
    WidgetTester tester, {
    String page = AppRoutes.shop,
    int build = 0,
    FakeProductRepository? products,
  }) async {
    await pumpApp(
      tester,
      login,
      cart: cart,
      orders: orders,
      sheet: sheet,
      products: products,
      settings: settings,
      build: build,
    );
    if (page != AppRoutes.shop) {
      GoRouter.of(tester.element(productSearch)).go(page);
      await tester.pumpAndSettle();
    }
  }

  group('payments_enabled', () {
    testWidgets('off: nobody can order, also not with the keyboard', (
      WidgetTester tester,
    ) async {
      await open(tester, page: AppRoutes.checkout);
      expect(isEnabled(tester, placeOrder), isTrue);
      expect(paused, findsNothing);
      for (final (String name, String text) in <(String, String)>[
        ('recipientName', 'Mona Ali'),
        ('phone', '0100 123 4567'),
        ('street', 'Tahrir 1'),
        ('city', 'Cairo'),
        ('country', 'EG'),
      ]) {
        await tester.enterText(find.byKey(Key('${name}Field')), text);
      }

      settings.set(ShopSettings.paymentsEnabled, false);
      await tester.pumpAndSettle();
      expect(isEnabled(tester, placeOrder), isFalse);
      expect(paused, findsOneWidget);
      expect(find.text(AppStrings.checkout.timeToPay), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(orders.calls, isNot(contains('checkout')));

      // What the customer entered is still there.
      settings.set(ShopSettings.paymentsEnabled, true);
      await tester.pumpAndSettle();
      await tester.ensureVisible(placeOrder);
      await tester.tap(placeOrder);
      await tester.pumpAndSettle();
      expect(orders.calls, contains('checkout'));
      expect(find.text('Mona Ali'), findsOneWidget);
    });

    testWidgets('off: an order can be cancelled, but not paid', (
      WidgetTester tester,
    ) async {
      orders.stored = orderOf(<int, int>{1: 3});
      settings.set(ShopSettings.paymentsEnabled, false);
      await open(tester, page: AppRoutes.order('o-1'));
      expect(isEnabled(tester, pay), isFalse);
      expect(paused, findsOneWidget);

      await tester.tap(find.byKey(const Key('cancelOrder')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirmCancel')));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.orders.cancelled), findsOneWidget);
      expect(paused, findsNothing);
    });

    testWidgets('off: a payment that has started goes on', (
      WidgetTester tester,
    ) async {
      orders
        ..stored = orderOf(<int, int>{1: 3})
        ..gate = Completer<void>();
      await open(tester, page: AppRoutes.order('o-1'));
      await tester.tap(pay);
      await tester.pump();
      settings.set(ShopSettings.paymentsEnabled, false);
      await tester.pump();
      await tester.pump();
      expect(paused, findsNothing);
      orders.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.orders.thanks), findsOneWidget);
    });
  });

  group('minimum_build', () {
    testWidgets('covers an app that is too old, and keeps its pages', (
      WidgetTester tester,
    ) async {
      await open(tester, page: AppRoutes.checkout, build: 5);
      await tester.enterText(find.byKey(const Key('cityField')), 'Cairo');
      settings.set(ShopSettings.minimumBuild, 5);
      await tester.pumpAndSettle();
      expect(update, findsNothing);

      settings.set(ShopSettings.minimumBuild, 6);
      await tester.pumpAndSettle();
      expect(update, findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(placeOrder.hitTestable(), findsNothing);

      settings.set(ShopSettings.minimumBuild, 0);
      await tester.pumpAndSettle();
      expect(update, findsNothing);
      expect(find.text('Cairo'), findsOneWidget);
    });

    testWidgets('a build without a number is never too old', (
      WidgetTester tester,
    ) async {
      settings.set(ShopSettings.minimumBuild, 1000);
      await open(tester);
      expect(update, findsNothing);
    });

    testWidgets('waits for a payment, also when its page was left', (
      WidgetTester tester,
    ) async {
      orders
        ..stored = orderOf(<int, int>{1: 3})
        ..gate = Completer<void>();
      await open(tester, page: AppRoutes.order('o-1'), build: 5);
      await tester.tap(pay);
      await tester.pump();
      settings.set(ShopSettings.minimumBuild, 6);
      await tester.pump(const Duration(seconds: 1));
      expect(update, findsNothing);
      await openTab(tester, AppStrings.shell.shop);
      expect(update, findsNothing);

      orders.gate!.complete();
      await tester.pumpAndSettle();
      expect(update, findsOneWidget);
    });

    testWidgets('fits on a small phone with large text', (
      WidgetTester tester,
    ) async {
      useSmallPhone(tester);
      settings.set(ShopSettings.minimumBuild, 6);
      await open(tester, build: 5);
      expect(update, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('shop_notice', () {
    testWidgets('is shown in the shop and at the checkout', (
      WidgetTester tester,
    ) async {
      await open(tester);
      expect(notice, findsNothing);
      settings.set(ShopSettings.shopNotice, 'Deliveries are late.');
      await tester.pumpAndSettle();
      expect(find.text('Deliveries are late.'), findsOneWidget);
      GoRouter.of(tester.element(productSearch)).go(AppRoutes.checkout);
      await tester.pumpAndSettle();
      expect(find.text('Deliveries are late.'), findsOneWidget);

      settings.set(ShopSettings.shopNotice, '  ');
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
    });

    testWidgets('is there too when the products cannot be loaded', (
      WidgetTester tester,
    ) async {
      settings.set(ShopSettings.shopNotice, 'We are working on it.');
      await open(
        tester,
        products: FakeProductRepository()..failure = const NetworkFailure(),
      );
      expect(find.text(StringsError.network), findsOneWidget);
      expect(notice, findsOneWidget);
    });

    testWidgets('a long one leaves room on a small phone', (
      WidgetTester tester,
    ) async {
      useSmallPhone(tester);
      settings.set(ShopSettings.shopNotice, 'Late again. ' * 16);
      await open(tester);
      expect(tester.takeException(), isNull);
      expect(notice, findsOneWidget);
    });
  });
}
