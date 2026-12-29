import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/fake_order_repository.dart';
import '../../../support/pump_app.dart';

void main() {
  late FakeAuthRepository login;
  late FakeOrderRepository orders;
  late FakeOrderFeed feed;
  late FakePaymentSheet sheet;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    orders = FakeOrderRepository()..stored = orderOf(<int, int>{1: 3, 2: 2});
    feed = FakeOrderFeed();
    sheet = FakePaymentSheet();
  });

  final Finder pay = find.byKey(const Key('payOrder'));
  final Finder cancel = find.byKey(const Key('cancelOrder'));
  final Finder explanation = find.byKey(const Key('orderExplanation'));

  String text(WidgetTester tester, Finder finder) =>
      tester.widget<Text>(finder).data!;
  String status(WidgetTester tester) =>
      text(tester, find.byKey(const Key('orderStatus')));

  Future<void> openOrder(WidgetTester tester, [String id = 'o-1']) async {
    await pumpApp(tester, login, orders: orders, feed: feed, sheet: sheet);
    GoRouter.of(tester.element(productSearch)).go(AppRoutes.order(id));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the order and the time left', (WidgetTester tester) async {
    await openOrder(tester);
    expect(status(tester), 'Waiting for payment');
    expect(text(tester, find.byKey(const Key('timeLeft'))), '15:00');
    expect(find.text('3 × Product 1'), findsOneWidget);
    expect(find.text('USD 3.00'), findsOneWidget);
    expect(find.text('USD 7.00'), findsOneWidget);
    expect(find.text('Mona Ali'), findsOneWidget);
    expect(find.text('01001234567'), findsOneWidget);
    expect(find.text('Tahrir 1'), findsOneWidget);

    await tester.pump(const Duration(seconds: 61));
    expect(text(tester, find.byKey(const Key('timeLeft'))), '13:59');
    expect(
      find.bySemanticsLabel(AppStrings.orders.spokenTimeLeft(839)),
      findsOneWidget,
    );
  });

  testWidgets('copies the order number', (WidgetTester tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await openOrder(tester);
    await tester.tap(find.byTooltip(AppStrings.orders.copyNumber));
    await tester.pumpAndSettle();
    expect(copied, 'o-1');
    expect(find.text(AppStrings.orders.numberCopied), findsOneWidget);
  });

  testWidgets('pays only once the server says so', (WidgetTester tester) async {
    orders.gate = Completer<void>();
    await openOrder(tester);
    await tester.tap(pay);
    await tester.pump();
    expect(isEnabled(tester, pay), isFalse);
    expect(status(tester), 'Waiting for payment');

    orders.gate!.complete();
    await tester.pumpAndSettle();
    expect(status(tester), 'Paid');
    expect(text(tester, explanation), AppStrings.orders.thanks);
    expect(pay, findsNothing);
    expect(cancel, findsNothing);
  });

  testWidgets('explains a failed payment and offers it again', (
    WidgetTester tester,
  ) async {
    orders.changeRefusal = const ServerFailure();
    await openOrder(tester);
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(text(tester, explanation), AppStrings.orders.paymentFailed);
    expect(isEnabled(tester, pay), isTrue);
  });

  group('with the checkout screen', () {
    setUp(
      () => orders.session = const SheetPayment(
        publicKey: 'public',
        clientSecret: 'secret',
      ),
    );

    testWidgets('waits for the confirmation of the server', (
      WidgetTester tester,
    ) async {
      await openOrder(tester);
      await tester.tap(pay);
      await tester.pump();
      await tester.pump();
      expect(text(tester, explanation), AppStrings.orders.confirming);
      expect(status(tester), 'Waiting for payment');
      expect(isEnabled(tester, pay), isFalse);
      expect(orders.calls, isNot(contains('pay')));

      orders.become(OrderStatus.paid);
      feed.hint(OrderEvent.paid);
      await tester.pumpAndSettle();
      expect(status(tester), 'Paid');
      expect(text(tester, explanation), AppStrings.orders.thanks);
    });

    testWidgets('says when the confirmation takes longer', (
      WidgetTester tester,
    ) async {
      await openOrder(tester);
      await tester.tap(pay);
      for (int i = 0; i < 16; i++) {
        await tester.pump(const Duration(seconds: 2));
      }
      await tester.pumpAndSettle();
      expect(text(tester, explanation), AppStrings.orders.paymentUnconfirmed);
      expect(isEnabled(tester, pay), isFalse);

      orders.become(OrderStatus.paid);
      feed.hint(OrderEvent.paid);
      await tester.pumpAndSettle();
      expect(status(tester), 'Paid');
    });

    testWidgets('closing it leaves the order as it was', (
      WidgetTester tester,
    ) async {
      sheet.result = PaymentSheetResult.closed;
      await openOrder(tester);
      await tester.tap(pay);
      await tester.pump();
      await tester.pump();
      expect(text(tester, explanation), AppStrings.orders.checking);
      expect(isEnabled(tester, pay), isFalse);
      for (int i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 2));
      }
      await tester.pumpAndSettle();
      expect(text(tester, explanation), AppStrings.orders.reserved);
      expect(isEnabled(tester, pay), isTrue);
    });
  });

  testWidgets('asks before it cancels', (WidgetTester tester) async {
    await openOrder(tester);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.orders.keep));
    await tester.pumpAndSettle();
    expect(orders.calls, isNot(contains('cancel')));

    await tester.tap(cancel);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmCancel')));
    await tester.pumpAndSettle();
    expect(status(tester), 'Cancelled');
    expect(text(tester, explanation), AppStrings.orders.cancelled);
    expect(pay, findsNothing);
  });

  testWidgets('turns off payment when the time is over, and says why', (
    WidgetTester tester,
  ) async {
    orders.stored = orderOf(<int, int>{1: 1}, secondsToPay: 2);
    await openOrder(tester);
    expect(pay, findsOneWidget);
    orders.become(OrderStatus.cancelled);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(pay, findsNothing);
    expect(cancel, findsNothing);
    expect(text(tester, explanation), AppStrings.orders.timeIsOver);
  });

  testWidgets('follows live messages while it is open', (
    WidgetTester tester,
  ) async {
    await openOrder(tester);
    expect(feed.watched, isNotEmpty);
    orders.become(OrderStatus.paid);
    feed.hint(OrderEvent.paid);
    await tester.pumpAndSettle();
    expect(status(tester), 'Paid');
    expect(feed.watched, <String>['o-1', 'o-1'], reason: 'list and page');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(feed.watched, <String>['o-1'], reason: 'the list');
  });

  testWidgets('an empty cart leads to the order that was not paid yet', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, login, orders: orders, feed: feed);
    await openTab(tester, AppStrings.shell.cart);
    await tester.tap(find.byKey(const Key('openUnpaidOrder')));
    await tester.pumpAndSettle();
    expect(find.text('o-1'), findsOneWidget);
  });

  testWidgets('loads again when the app comes back', (
    WidgetTester tester,
  ) async {
    await openOrder(tester);
    orders.become(OrderStatus.paid);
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
    expect(status(tester), 'Paid');
  });

  testWidgets('keeps the order when loading it again fails', (
    WidgetTester tester,
  ) async {
    await openOrder(tester);
    orders.refusal = const NetworkFailure();
    await tester.fling(find.byType(Divider), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.common.staleData), findsOneWidget);
    expect(find.text('o-1'), findsOneWidget);
  });

  testWidgets('an order of someone else is not shown', (
    WidgetTester tester,
  ) async {
    await openOrder(tester, 'o-2');
    expect(find.text(StringsError.notFound), findsOneWidget);
    expect(feed.watched, isNot(contains('o-2')));
  });

  testWidgets('an open question closes with the login', (
    WidgetTester tester,
  ) async {
    await openOrder(tester);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    login.expire();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.orders.cancelQuestion), findsNothing);
    expect(loginButton, findsOneWidget);
  });

  testWidgets('shows what happened and when, and follows the order', (
    WidgetTester tester,
  ) async {
    await openOrder(tester);
    final Finder ordered = find.byKey(const Key('step-pending'));
    final Finder shipped = find.byKey(const Key('step-shipped'));
    await tester.scrollUntilVisible(
      ordered,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(text(tester, ordered), 'Ordered');
    expect(find.text('Dec 25, 2026, 6:05 PM'), findsOneWidget);
    expect(shipped, findsNothing);

    orders.become(OrderStatus.shipped);
    feed.hint(OrderEvent.shipped);
    await tester.pumpAndSettle();
    expect(shipped, findsOneWidget);
    expect(find.text('Dec 25, 2026, 8:05 PM'), findsOneWidget);
  });

  testWidgets('keeps the timeline while it is out of sight', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await openOrder(tester);
    final Finder page = find.byType(ListView).last;
    for (int i = 0; i < 2; i++) {
      await tester.drag(page, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('step-pending')), findsOneWidget);
      await tester.drag(page, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }
    expect(orders.calls.where((String c) => c == 'timeline'), hasLength(1));
  });

  testWidgets('a timeline that failed leaves the page and can be retried', (
    WidgetTester tester,
  ) async {
    orders.timelineRefusal = const ServerFailure();
    await openOrder(tester);
    expect(status(tester), 'Waiting for payment');
    final Finder retry = find.text(AppStrings.common.retry);
    await tester.scrollUntilVisible(
      retry,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    orders.timelineRefusal = null;
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
    expect(find.byKey(const Key('step-pending')), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (
    WidgetTester tester,
  ) async {
    useSmallPhone(tester);
    await openOrder(tester);
    expect(tester.takeException(), isNull);
    await tester.dragUntilVisible(
      cancel,
      find.byType(ListView).last,
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
