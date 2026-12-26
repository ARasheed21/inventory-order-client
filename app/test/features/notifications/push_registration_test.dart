import 'dart:async';

import 'package:app_push_firebase/app_push_firebase.dart';
import 'package:app_push_firebase/testing.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_device_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/pump_app.dart';

void main() {
  late FakeAuthRepository login;
  late FakePushMessages push;
  late FakeDeviceRepository devices;
  late FakePushMemory memory;
  late FakeOrderRepository orders;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    push = FakePushMessages(currentPermission: PushPermission.allowed);
    devices = FakeDeviceRepository();
    memory = FakePushMemory();
    orders = FakeOrderRepository()..stored = orderOf(<int, int>{1: 1});
  });

  final Finder turnOn = find.byKey(const Key('turnOnPush'));

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    login,
    push: push,
    devices: devices,
    pushMemory: memory,
    orders: orders,
  );

  Future<void> openOrder(WidgetTester tester) async {
    await start(tester);
    GoRouter.of(tester.element(productSearch)).go(AppRoutes.order('o-1'));
    await tester.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final AppLifecycleState state in <AppLifecycleState>[
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  group('who allows messages', () {
    testWidgets('is registered at the start of the app', (tester) async {
      await start(tester);
      expect(devices.sent, ['address']);
      expect(memory.registered, isTrue);

      push.changeAddress('new');
      await tester.pumpAndSettle();
      expect(devices.sent, ['address', 'new']);
    });

    testWidgets('is registered after a login', (tester) async {
      login = FakeAuthRepository();
      await start(tester);
      expect(push.registered, isFalse);
      await login.login('alice', 'pw');
      await tester.pumpAndSettle();
      expect(devices.sent, ['address']);
    });

    testWidgets('is told to the server again when it was not reached', (
      tester,
    ) async {
      devices.refusal = const NetworkFailure();
      await start(tester);
      devices.refusal = null;
      await comeBack(tester);
      await comeBack(tester);
      expect(devices.sent, ['address', 'address']);
    });

    testWidgets('is registered later when Google was not reached', (
      tester,
    ) async {
      push.online = false;
      await start(tester);
      expect(devices.sent, isEmpty);
      push.online = true;
      await comeBack(tester);
      expect(devices.sent, ['address']);
    });
  });

  group('a logout', () {
    testWidgets('ends the messages', (tester) async {
      await start(tester);
      await login.logout();
      await tester.pumpAndSettle();
      expect(push.registered, isFalse);
      expect(memory.registered, isFalse);
      push.changeAddress('late');
      await tester.pumpAndSettle();
      expect(devices.sent, ['address']);
    });

    testWidgets('without a connection is finished at the next start', (
      tester,
    ) async {
      await start(tester);
      push.online = false;
      await login.logout();
      await tester.pumpAndSettle();
      expect(memory.registered, isTrue);

      push.online = true;
      await tester.pumpWidget(const SizedBox());
      await start(tester);
      expect(push.registered, isFalse);
      expect(memory.registered, isFalse);
    });

    testWidgets('and the login of someone else move the messages', (
      tester,
    ) async {
      await start(tester);
      unawaited(login.logout());
      await login.login('bob', 'pw');
      await tester.pumpAndSettle();
      expect(devices.sent, ['address', 'address']);
      expect(push.registered, isTrue);
      expect(memory.registered, isTrue);
    });
  });

  testWidgets('Google hears nothing of a phone that never registered', (
    tester,
  ) async {
    login = FakeAuthRepository();
    push.registered = true; // Would be undone by any call.
    await start(tester);
    expect(push.registered, isTrue);
  });

  testWidgets('staff get no messages', (tester) async {
    login = FakeAuthRepository(stored: sessionOf('wil', role: Role.warehouse));
    await start(tester);
    expect(push.registered, isFalse);
  });

  group('the order page', () {
    testWidgets('offers messages, and turns them on', (tester) async {
      push.currentPermission = PushPermission.notAsked;
      await openOrder(tester);
      expect(push.questions, 0);
      await tester.ensureVisible(turnOn);
      await tester.tap(turnOn);
      await tester.pumpAndSettle();
      expect(devices.sent, ['address']);
      expect(turnOn, findsNothing);
    });

    testWidgets('does not ask again after a no', (tester) async {
      push
        ..currentPermission = PushPermission.notAsked
        ..answer = PushPermission.refused;
      await openOrder(tester);
      await tester.ensureVisible(turnOn);
      await tester.tap(turnOn);
      await tester.pumpAndSettle();
      expect(turnOn, findsNothing);
      await comeBack(tester);
      expect(turnOn, findsNothing);
      expect(push.registered, isFalse);
    });

    testWidgets('points to the settings, and notices the change there', (
      tester,
    ) async {
      push.currentPermission = PushPermission.blocked;
      await openOrder(tester);
      expect(find.text(AppStrings.push.blocked), findsOneWidget);
      push.currentPermission = PushPermission.allowed;
      await comeBack(tester);
      expect(find.text(AppStrings.push.blocked), findsNothing);
      expect(devices.sent, ['address']);
    });

    testWidgets('offers nothing for a delivered order', (tester) async {
      push.currentPermission = PushPermission.notAsked;
      orders.become(OrderStatus.delivered);
      await openOrder(tester);
      expect(turnOn, findsNothing);
    });

    testWidgets('offers nothing where messages are impossible', (tester) async {
      push.currentPermission = PushPermission.unavailable;
      await openOrder(tester);
      expect(turnOn, findsNothing);
      expect(find.text(AppStrings.push.blocked), findsNothing);
    });

    testWidgets('fits on a small phone with large text', (tester) async {
      useSmallPhone(tester);
      push.currentPermission = PushPermission.notAsked;
      await openOrder(tester);
      await tester.dragUntilVisible(
        turnOn,
        find.byType(ListView).last,
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      await tester.tap(turnOn);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(devices.sent, ['address']);
    });
  });
}
