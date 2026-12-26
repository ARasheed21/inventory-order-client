/// Following an order on a device against the real backend: PRD stories 28 to
/// 31. The backend needs its `dev,local` profiles, whose demo accounts ship the
/// order, and the sample products, see `app/tool/e2e.sh`.
library;

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventory_app/config/app_env.dart';

import 'support/journey.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('find an order and follow it to the door', (
    WidgetTester tester,
  ) async {
    await storage.clear();
    await startApp(tester);
    await waitFor(tester, find.text(AppStrings.auth.goToRegister));
    // A new customer, without orders.
    await tap(tester, find.text(AppStrings.auth.goToRegister));
    await waitFor(tester, emailField);
    await register(tester, 'e2e${DateTime.now().millisecondsSinceEpoch}l');
    await waitFor(tester, productSearch);
    await openTab(tester, AppStrings.shell.orders);
    await waitFor(tester, find.text(AppStrings.orders.none));

    // Stories 28 and 30: both orders are in the list, the newest first.
    final String first = await orderALamp(tester);
    final String second = await orderALamp(tester);
    await tap(tester, find.byType(BackButton));
    await waitFor(tester, _row(first));
    await waitFor(tester, _row(second));
    expect(
      tester.getTopLeft(_row(second)).dy,
      lessThan(tester.getTopLeft(_row(first)).dy),
    );
    expect(_inRow(second, OrderStatus.pending), findsOneWidget);

    // Story 29 in the list: only a live message tells of this payment. Gives
    // the connection a moment, as it opens after the list.
    await tester.pump(const Duration(seconds: 2));
    (await getIt<OrderRepository>().pay(
      second,
    )).getOrElse((Failure f) => fail('The payment failed: $f'));
    await waitFor(tester, _inRow(second, OrderStatus.paid));

    // Stories 29 and 31 on the page: the warehouse ships and delivers it.
    await tap(tester, _row(second));
    await _waitForStep(tester, OrderStatus.paid);
    await tester.pump(const Duration(seconds: 2));
    final Dio warehouse = await _logInAsWarehouse();
    await warehouse.post<void>('/orders/$second/ship');
    await _waitForStep(tester, OrderStatus.shipped);
    await warehouse.post<void>('/orders/$second/deliver');
    await _waitForStep(tester, OrderStatus.delivered);
    for (final OrderStatus status in <OrderStatus>[
      OrderStatus.pending,
      OrderStatus.paid,
      OrderStatus.shipped,
    ]) {
      expect(_step(status), findsOneWidget);
    }

    await tap(tester, find.byType(BackButton));
    await waitFor(tester, _inRow(second, OrderStatus.delivered));
    expect(_inRow(first, OrderStatus.pending), findsOneWidget);
  });
}

Finder _row(String id) => find.byKey(ValueKey<String>(id));

Finder _inRow(String id, OrderStatus status) => find.descendant(
  of: _row(id),
  matching: find.text(AppStrings.orders.status(status)),
);

Finder _step(OrderStatus status) => find.byKey(Key('step-${status.name}'));

/// The timeline is at the end of the page, which builds only what is near.
Future<void> _waitForStep(WidgetTester tester, OrderStatus status) async {
  await waitFor(tester, find.text(AppStrings.orders.status(status)));
  await tester.drag(find.byType(ListView).last, const Offset(0, -1000));
  await waitFor(tester, _step(status));
}

/// The demo account of the `dev` and `local` profiles.
Future<Dio> _logInAsWarehouse() async {
  final Dio dio = Dio(
    BaseOptions(baseUrl: AppEnv.load().apiBaseUrl.toString()),
  );
  final Response<Map<String, dynamic>> login = await dio.post(
    '/auth/login',
    data: <String, String>{'username': 'warehouse', 'password': 'warehouse'},
  );
  dio.options.headers['Authorization'] = 'Bearer ${login.data!['accessToken']}';
  return dio;
}
