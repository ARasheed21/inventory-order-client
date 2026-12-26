import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:app_push_firebase/testing.dart';
import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/pump_app.dart';

const PushMessage shipped = PushMessage(
  title: 'Your order is on its way',
  text: 'Tap to see the order.',
  data: <String, String>{'type': 'ORDER_SHIPPED', 'orderId': 'o-1'},
);

void main() {
  late FakeAuthRepository login;
  late FakePushMessages push;
  late FakeOrderRepository orders;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    push = FakePushMessages();
    orders = FakeOrderRepository()..stored = orderOf(<int, int>{1: 1});
  });

  final Finder orderStatus = find.byKey(const Key('orderStatus'));
  final Finder cancel = find.byKey(const Key('cancelOrder'));

  Future<void> start(WidgetTester tester) =>
      pumpApp(tester, login, push: push, orders: orders);

  Future<void> go(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(location);
    await tester.pumpAndSettle();
  }

  group('a tap', () {
    testWidgets('that starts the app opens the order, and back leads to all '
        'orders', (tester) async {
      push.tap(shipped);
      await start(tester);
      expect(orderStatus, findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(orderStatus, findsNothing);
      expect(find.text('Orders'), findsWidgets);
    });

    testWidgets('while the app runs opens the order', (tester) async {
      await start(tester);
      push.tap(shipped);
      await tester.pumpAndSettle();
      expect(orderStatus, findsOneWidget);
    });

    testWidgets('closes what lies on top of the page', (tester) async {
      orders.older = <Order>[
        orderOf(<int, int>{2: 1}, id: 'o-2'),
      ];
      await start(tester);
      await go(tester, AppRoutes.order('o-1'));
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      push.tap(const PushMessage(data: <String, String>{'orderId': 'o-2'}));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(orders.calls, isNot(contains('cancel')));
    });

    testWidgets('of whoever is logged out leads to the login, and then to the '
        'shop', (tester) async {
      login = FakeAuthRepository();
      push.tap(shipped);
      await start(tester);
      expect(loginButton, findsOneWidget);
      await login.login('alice', 'pw');
      await tester.pumpAndSettle();
      expect(productSearch, findsOneWidget);
    });

    testWidgets('after which the login turns out to be over leads back to the '
        'order', (tester) async {
      push.tap(shipped);
      await start(tester);
      login.expire();
      await tester.pumpAndSettle();
      expect(loginButton, findsOneWidget);
      await login.login('alice', 'pw');
      await tester.pumpAndSettle();
      expect(orderStatus, findsOneWidget);
    });

    testWidgets('on the order of someone else shows that it is not there', (
      tester,
    ) async {
      push.tap(
        const PushMessage(data: <String, String>{'orderId': 'not-mine'}),
      );
      await start(tester);
      expect(find.text(StringsError.notFound), findsOneWidget);
    });

    testWidgets('on something that is no order changes nothing', (
      tester,
    ) async {
      await start(tester);
      push.tap(const PushMessage(title: 'x'));
      await tester.pumpAndSettle();
      expect(productSearch, findsOneWidget);
    });
  });

  group('a message while the app is open', () {
    testWidgets('is shown, with a way to the order', (tester) async {
      await start(tester);
      push.arrive(shipped);
      await tester.pumpAndSettle();
      expect(find.text('Your order is on its way'), findsOneWidget);
      await tester.tap(find.text(AppStrings.push.view));
      await tester.pumpAndSettle();
      expect(orderStatus, findsOneWidget);
    });

    testWidgets('about the open order loads it again', (tester) async {
      await start(tester);
      await go(tester, AppRoutes.order('o-1'));
      orders.become(OrderStatus.shipped);
      push.arrive(shipped);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(orderStatus).data, 'Shipped');
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('is not shown to whoever is logged out', (tester) async {
      login = FakeAuthRepository();
      await start(tester);
      push.arrive(shipped);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
