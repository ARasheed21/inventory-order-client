import 'package:core/core.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_order_repository.dart';

const OrderStatus _pending = OrderStatus.pending;
const OrderStatus _paid = OrderStatus.paid;

void main() {
  late FakeAuthRepository login;
  late FakeOrderRepository server;
  late ProviderContainer container;

  setUp(() {
    login = FakeAuthRepository()
      ..current = Session(
        userId: 'u-1',
        username: 'alice',
        role: Role.customer,
        accessToken: 'access',
        refreshToken: 'refresh',
        accessExpiresAt: DateTime.utc(2030),
      );
    server = FakeOrderRepository();
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(login),
        orderRepositoryProvider.overrideWithValue(server),
        orderFeedProvider.overrideWithValue(FakeOrderFeed()),
      ],
    );
  });
  tearDown(() => container.dispose());

  AsyncState<List<OrderStep>> state() =>
      container.read(orderTimelineNotifierProvider('o-1'));
  List<OrderStatus>? steps() =>
      state().dataOrNull?.map((OrderStep s) => s.status).toList();
  List<TimelineRequest> requests() => server.timelineRequests;

  Order having(OrderStatus status) => orderOf(<int, int>{1: 1}, status: status);

  Future<void> loadOrder(OrderStatus status) async {
    container.read(orderNotifierProvider('o-1').notifier).refresh();
    await server.last.answer(having(status));
    await pumpEventQueue();
  }

  /// Opens the page of an order that waits for its payment.
  Future<void> open() async {
    server.remembered['o-1'] = having(_pending);
    container
      ..listen(orderNotifierProvider('o-1'), (_, _) {})
      ..listen(orderTimelineNotifierProvider('o-1'), (_, _) {});
    await pumpEventQueue();
  }

  test('loads what happened, once', () async {
    await open();
    expect(state().isLoading, isTrue);
    await requests().single.answer(<OrderStatus>[_pending]);
    expect(steps(), <OrderStatus>[_pending]);
    await loadOrder(_pending);
    expect(requests(), hasLength(1));
  });

  test('loads again when the order has moved on', () async {
    await open();
    await requests().last.answer(<OrderStatus>[_pending]);
    await loadOrder(_paid);
    expect(requests(), hasLength(2));
    expect(steps(), <OrderStatus>[_pending]);
    await requests().last.answer(<OrderStatus>[_pending, _paid]);
    expect(steps(), <OrderStatus>[_pending, _paid]);
  });

  test('an answer from before the change does not count', () async {
    await open();
    final TimelineRequest before = requests().last;
    await loadOrder(_paid);
    await requests().last.answer(<OrderStatus>[_pending, _paid]);
    await before.answer(<OrderStatus>[_pending]);
    expect(steps(), <OrderStatus>[_pending, _paid]);
  });

  test('a failure hides steps that do not fit the order any more', () async {
    await open();
    await requests().last.answer(<OrderStatus>[_pending]);
    await loadOrder(_paid);
    await requests().last.fail();
    expect(state(), const AsyncState<List<OrderStep>>.error(NetworkFailure()));
  });

  test('a failure keeps steps that still fit', () async {
    await open();
    await requests().last.answer(<OrderStatus>[_pending]);
    container.read(orderTimelineNotifierProvider('o-1').notifier).refresh();
    await requests().last.fail();
    expect(steps(), <OrderStatus>[_pending]);
  });

  test('recovers together with the order', () async {
    await open();
    await requests().last.fail();
    await server.last.fail();
    expect(requests(), hasLength(1));
    await loadOrder(_pending);
    expect(requests(), hasLength(2));
    await requests().last.answer(<OrderStatus>[_pending]);
    expect(steps(), <OrderStatus>[_pending]);
  });

  test('an answer after the logout is dropped', () async {
    await open();
    login.become(null);
    await pumpEventQueue();
    await requests().last.answer(<OrderStatus>[_pending]);
    expect(state().isLoading, isTrue);
  });
}
