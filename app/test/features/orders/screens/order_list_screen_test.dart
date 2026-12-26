import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_order_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeAuthRepository login;
  late FakeOrderRepository orders;
  late FakeOrderFeed feed;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    orders = FakeOrderRepository()..stored = orderOf(<int, int>{1: 3, 2: 2});
    feed = FakeOrderFeed();
  });

  Finder row(String id) => find.byKey(ValueKey<String>(id));
  Finder inRow(String id, String text) =>
      find.descendant(of: row(id), matching: find.text(text));

  Future<void> openList(WidgetTester tester) async {
    await pumpApp(tester, login, orders: orders, feed: feed);
    await openTab(tester, AppStrings.shell.orders);
  }

  List<Order> delivered(int count) => <Order>[
    for (int i = 0; i < count; i++)
      orderOf(<int, int>{3: 1}, id: 'old-$i', status: OrderStatus.delivered),
  ];

  testWidgets('shows date, products, total and status of each order', (
    WidgetTester tester,
  ) async {
    orders.older = delivered(1);
    await openList(tester);
    expect(inRow('o-1', '3 × Product 1, 2 × Product 2'), findsOneWidget);
    expect(inRow('o-1', 'Dec 25, 2026, 6:05 PM'), findsOneWidget);
    expect(inRow('o-1', 'USD 7.00'), findsOneWidget);
    expect(inRow('o-1', 'Waiting for payment'), findsOneWidget);
    expect(inRow('old-0', 'Delivered'), findsOneWidget);
  });

  testWidgets('follows live messages', (WidgetTester tester) async {
    await openList(tester);
    orders.become(OrderStatus.shipped);
    feed.hint(OrderEvent.shipped);
    await tester.pumpAndSettle();
    expect(inRow('o-1', 'Shipped'), findsOneWidget);
  });

  testWidgets('an order that is too late to pay does not wait for payment', (
    WidgetTester tester,
  ) async {
    orders.stored = orderOf(<int, int>{1: 1}, secondsToPay: 0);
    await openList(tester);
    expect(inRow('o-1', AppStrings.orders.notPaid), findsOneWidget);
    expect(inRow('o-1', 'Waiting for payment'), findsNothing);
  });

  testWidgets('opens an order and shows its payment when coming back', (
    WidgetTester tester,
  ) async {
    await openList(tester);
    await tester.tap(row('o-1'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.orders.number), findsOneWidget);
    await tester.tap(find.byKey(const Key('payOrder')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(inRow('o-1', 'Paid'), findsOneWidget);
  });

  testWidgets('without orders it leads to the shop', (
    WidgetTester tester,
  ) async {
    orders.stored = null;
    await openList(tester);
    expect(find.text(AppStrings.orders.none), findsOneWidget);
    await tester.tap(find.text(AppStrings.cart.goToShop));
    await tester.pumpAndSettle();
    expect(productSearch, findsOneWidget);
  });

  testWidgets('a failure can be tried again', (WidgetTester tester) async {
    orders.refusal = const NetworkFailure();
    await openList(tester);
    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    orders.refusal = null;
    await tester.tap(find.text(AppStrings.common.retry));
    await tester.pumpAndSettle();
    expect(row('o-1'), findsOneWidget);
  });

  testWidgets('keeps the orders when loading them again fails', (
    WidgetTester tester,
  ) async {
    await openList(tester);
    orders.refusal = const NetworkFailure();
    await tester.fling(row('o-1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(row('o-1'), findsOneWidget);

    orders.refusal = null;
    await openTab(tester, AppStrings.shell.orders);
    expect(find.text(AppStrings.common.staleData), findsNothing);
  });

  testWidgets('without a connection it shows the orders on the phone', (
    WidgetTester tester,
  ) async {
    orders
      ..onPhone = delivered(2)
      ..refusal = const NetworkFailure();
    await openList(tester);
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(row('old-0'), findsOneWidget);
    expect(row('old-1'), findsOneWidget);
  });

  testWidgets('loads the next orders while scrolling, also after a failure', (
    WidgetTester tester,
  ) async {
    orders
      ..older = delivered(30)
      ..nextPageRefusal = const NetworkFailure();
    await openList(tester);
    expect(orders.calls, isNot(contains('list 1')));
    final Finder retry = find.text(AppStrings.common.retry);
    final Finder scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(retry, 400, scrollable: scrollable);
    await tester.pumpAndSettle();
    orders.nextPageRefusal = null;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(row('old-29'), 400, scrollable: scrollable);
    expect(row('old-29'), findsOneWidget);
  });

  testWidgets('loads again when the app comes back', (
    WidgetTester tester,
  ) async {
    await openList(tester);
    orders.become(OrderStatus.delivered);
    for (final AppLifecycleState state in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(inRow('o-1', 'Delivered'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    orders.older = delivered(3);
    await openList(tester);
    expect(tester.takeException(), isNull);
    expect(row('o-1'), findsOneWidget);
  });
}
