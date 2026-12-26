import 'package:app_telemetry_firebase/testing.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_cart_repository.dart';
import '../support/pump_app.dart';

void main() {
  late RecordingAnalytics analytics;
  late FakeCartRepository cart;

  setUp(() {
    analytics = RecordingAnalytics();
    cart = FakeCartRepository();
  });

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    FakeAuthRepository(stored: sessionOf('alice')),
    cart: cart,
    analytics: analytics,
  );

  testWidgets('names the screens without ids, tabs included', (
    WidgetTester tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    await openTab(tester, AppStrings.shell.cart);
    await openTab(tester, AppStrings.shell.shop);
    expect(analytics.screens, <String>[
      '/',
      '/products/:id',
      '/cart',
      '/products/:id',
    ]);
  });

  testWidgets('without a login the login page is the screen', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository(), analytics: analytics);
    expect(analytics.screens, <String>['/login']);
  });

  List<String> checkouts() => <String>[
    for (final AnalyticsEvent event in analytics.events)
      if (event is CheckoutBegun) '$event',
  ];

  testWidgets('opening the checkout counts once', (WidgetTester tester) async {
    cart.units.addAll(<int, int>{1: 3, 2: 2});
    await start(tester);
    await openTab(tester, AppStrings.shell.cart);
    expect(checkouts(), isEmpty);
    await tester.tap(find.byKey(const Key('checkOut')));
    await tester.pumpAndSettle();
    await openTab(tester, AppStrings.shell.shop);
    await openTab(tester, AppStrings.shell.cart);
    expect(checkouts(), <String>['begin_checkout {units: 5}']);
  });

  testWidgets('an empty cart begins no checkout', (WidgetTester tester) async {
    await start(tester);
    final BuildContext context = tester.element(find.byType(NavigationBar));
    GoRouter.of(context).go(AppRoutes.checkout);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.checkout.title), findsWidgets);
    expect(checkouts(), isEmpty);
  });
}
