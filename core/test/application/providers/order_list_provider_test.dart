import 'package:core/core.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/fake_time.dart';

Session _sessionOf(String username) => Session(
  userId: 'id-$username',
  username: username,
  role: Role.customer,
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);

/// Orders with the numbers [from] down to [to]; the newest has the highest.
List<Order> _orders(
  int from,
  int to, {
  OrderStatus status = OrderStatus.delivered,
}) => <Order>[
  for (int i = from; i >= to; i--)
    orderOf(<int, int>{1: 1}, id: 'o-$i', status: status),
];

void main() {
  late FakeAuthRepository login;
  late FakeOrderRepository server;
  late FakeOrderFeed feed;
  late ProviderContainer container;
  late ProviderSubscription<AsyncState<OrderList>> screen;

  setUp(() {
    login = FakeAuthRepository()..current = _sessionOf('alice');
    server = FakeOrderRepository();
    feed = FakeOrderFeed();
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(login),
        orderRepositoryProvider.overrideWithValue(server),
        orderFeedProvider.overrideWithValue(feed),
        paymentSheetProvider.overrideWithValue(FakePaymentSheet()),
      ],
    );
  });
  tearDown(() => container.dispose());

  OrderListNotifier notifier() =>
      container.read(orderListNotifierProvider.notifier);
  AsyncState<OrderList> state() => container.read(orderListNotifierProvider);
  OrderList list() => state().dataOrNull!;
  List<String> ids() => <String>[for (final Order o in list().orders) o.id];
  List<ListRequest> requests() => server.listRequests;

  Future<void> open([List<Order>? orders, bool hasMore = false]) async {
    screen = container.listen(orderListNotifierProvider, (_, _) {});
    await pumpEventQueue();
    if (orders != null) await requests().last.answer(orders, hasMore: hasMore);
  }

  /// Opens the list and loads its second page: the orders 40 to 1.
  Future<void> openTwoPages() async {
    await open(_orders(40, 21), true);
    notifier().loadMore();
    await pumpEventQueue();
    await requests().last.answer(_orders(20, 1), hasMore: true);
  }

  test('loads the newest orders', () async {
    await open();
    expect(state().isLoading, isTrue);
    await requests().single.answer(_orders(2, 1));
    expect(ids(), <String>['o-2', 'o-1']);
    expect(list().more, const AsyncState<bool>.data(false));
    expect(list().outdated, isFalse);
  });

  test('a first load that failed can be tried again', () async {
    await open();
    await requests().last.fail();
    expect(state(), const AsyncState<OrderList>.error(NetworkFailure()));
    notifier().refresh();
    expect(state().isLoading, isTrue);
    await requests().last.answer(_orders(1, 1));
    expect(ids(), <String>['o-1']);
  });

  test('without orders there is an empty list', () async {
    await open(<Order>[]);
    expect(list().orders, isEmpty);
    expect(feed.watched, isEmpty);
  });

  group('the next page', () {
    test('is added once, and not after the last one', () async {
      await open(_orders(40, 21), true);
      notifier()
        ..loadMore()
        ..loadMore();
      await pumpEventQueue();
      expect(list().more.isLoading, isTrue);
      expect(requests().map((ListRequest r) => r.page), <int>[0, 1]);
      await requests().last.answer(_orders(20, 1));
      expect(ids(), hasLength(40));
      await notifier().loadMore();
      expect(requests(), hasLength(2));
    });

    test('brings no order twice when new ones moved the pages', () async {
      await open(_orders(40, 21), true);
      notifier().loadMore();
      await pumpEventQueue();
      await requests().last.answer(_orders(22, 3), hasMore: true);
      expect(ids(), <String>[for (int i = 40; i >= 3; i--) 'o-$i']);
      notifier().loadMore();
      await pumpEventQueue();
      expect(requests().last.page, 2);
    });

    test('can be tried again after a failure', () async {
      await open(_orders(40, 21), true);
      notifier().loadMore();
      await pumpEventQueue();
      await requests().last.fail();
      expect(list().more, const AsyncState<bool>.error(NetworkFailure()));
      expect(ids(), hasLength(20));
      notifier().loadMore();
      await pumpEventQueue();
      expect(requests().last.page, 1);
      await requests().last.answer(_orders(20, 1));
      expect(ids(), hasLength(40));
    });

    test('waits for a refresh', () async {
      await open(_orders(40, 21), true);
      notifier().refresh();
      notifier().loadMore();
      await pumpEventQueue();
      expect(requests(), hasLength(2));
      await requests().last.answer(_orders(40, 21), hasMore: true);
      expect(requests().map((ListRequest r) => r.page), <int>[0, 0, 1]);
    });

    test('is given up for a refresh, also when that fails', () async {
      await open(_orders(40, 21), true);
      notifier().loadMore();
      await pumpEventQueue();
      final ListRequest next = requests().last;
      notifier().refresh();
      await requests().last.fail();
      await next.answer(_orders(20, 1));
      expect(ids(), hasLength(20));
      expect(list().more, const AsyncState<bool>.data(true));
      expect(list().outdated, isTrue);
    });
  });

  group('a refresh', () {
    test('reads as many orders as are shown', () async {
      await openTwoPages();
      notifier().refresh();
      await requests().last.answer(_orders(41, 22), hasMore: true);
      expect(ids().first, 'o-40', reason: 'waits for all of them');
      expect(requests().last.page, 1);
      await requests().last.answer(_orders(21, 2), hasMore: true);
      expect(ids(), <String>[for (int i = 41; i >= 2; i--) 'o-$i']);
      expect(requests(), hasLength(4));
      notifier().loadMore();
      await pumpEventQueue();
      expect(requests().last.page, 2);
    });

    test('that fails keeps the list and marks it', () async {
      await openTwoPages();
      notifier().refresh();
      await requests().last.answer(_orders(41, 22), hasMore: true);
      await requests().last.fail();
      expect(ids(), hasLength(40));
      expect(list().outdated, isTrue);
      notifier().loadMore();
      await pumpEventQueue();
      expect(list().outdated, isTrue, reason: 'the others are still old');
      notifier().refresh();
      await requests().last.answer(_orders(3, 1));
      expect(list().outdated, isFalse);
    });

    test('that is asked for during another one follows it', () async {
      await open(_orders(1, 1));
      notifier().refresh();
      bool done = false;
      notifier().refresh().then((_) => done = true);
      notifier().refresh();
      expect(requests(), hasLength(2));
      await requests().last.answer(_orders(1, 1));
      expect(requests(), hasLength(3));
      expect(done, isFalse);
      await requests().last.answer(_orders(2, 1));
      expect(done, isTrue);
      expect(requests(), hasLength(3));
      expect(ids(), hasLength(2));
    });
  });

  group('live messages', () {
    test('are followed for unfinished orders only', () async {
      await open(<Order>[
        ..._orders(5, 5, status: OrderStatus.pending),
        ..._orders(4, 4, status: OrderStatus.paid),
        ..._orders(3, 3, status: OrderStatus.shipped),
        ..._orders(2, 2),
        ..._orders(1, 1, status: OrderStatus.cancelled),
      ]);
      expect(feed.watched, <String>['o-5', 'o-4', 'o-3']);

      await feed.hint(OrderEvent.delivered, orderId: 'o-3');
      await pumpEventQueue();
      await requests().last.answer(<Order>[
        ..._orders(6, 6, status: OrderStatus.pending),
        ..._orders(5, 4, status: OrderStatus.paid),
        ..._orders(3, 1),
      ]);
      expect(list().orders[3].status, OrderStatus.delivered);
      expect(feed.watched, <String>['o-5', 'o-4', 'o-6']);

      screen.close();
      await pumpEventQueue();
      expect(feed.watched, isEmpty);
    });

    test('are followed for the newest 20 orders only', () async {
      await open(_orders(40, 21, status: OrderStatus.paid), true);
      notifier().loadMore();
      await pumpEventQueue();
      await requests().last.answer(_orders(20, 1, status: OrderStatus.paid));
      expect(feed.watched, hasLength(20));
      notifier().refresh();
      await requests().last.answer(
        _orders(40, 21, status: OrderStatus.paid),
        hasMore: true,
      );
      await requests().last.answer(_orders(20, 1, status: OrderStatus.paid));
      expect(feed.watched, hasLength(20));
    });

    test('of many orders at once cause one load', () async {
      await open(_orders(3, 1, status: OrderStatus.paid));
      await feed.send(const OrderFeedConnected());
      await pumpEventQueue();
      expect(requests(), hasLength(2));
      await requests().last.answer(_orders(3, 1, status: OrderStatus.paid));
      expect(requests(), hasLength(2));
    });

    test('of a connection that is open already do not go round', () async {
      feed.connected = true;
      await open(_orders(3, 1, status: OrderStatus.paid));
      expect(requests(), hasLength(2));
      await requests().last.answer(_orders(3, 1, status: OrderStatus.paid));
      expect(requests(), hasLength(2));

      notifier().refresh();
      await requests().last.answer(_orders(4, 1, status: OrderStatus.paid));
      expect(requests(), hasLength(4), reason: 'follows the new order');
      await requests().last.answer(_orders(4, 1, status: OrderStatus.paid));
      expect(requests(), hasLength(4));
    });
  });

  group('the time to pay', () {
    /// Runs [body] with a clock that only moves when the test says so.
    void timed(void Function(FakeTime time) body) =>
        withFakeTime((FakeTime time) {
          body(time);
          container.dispose();
          time.flushMicrotasks();
        });

    Order unpaid(int number, int seconds) =>
        orderOf(<int, int>{1: 1}, id: 'o-$number', secondsToPay: seconds);

    void show(FakeTime time, List<Order> orders, {bool hasMore = false}) {
      requests().last.answer(orders, hasMore: hasMore);
      time.elapse(Duration.zero);
    }

    List<bool> tooLate() => <bool>[
      for (final Order o in list().orders) o.isTooLateToPay,
    ];

    test('ends while the list is open, also without a connection', () {
      timed((FakeTime time) {
        open();
        time.flushMicrotasks();
        show(time, <Order>[unpaid(2, 60), unpaid(1, 5)]);
        time.elapse(const Duration(seconds: 4));
        expect(tooLate(), <bool>[false, false]);

        time.elapse(const Duration(seconds: 1));
        expect(tooLate(), <bool>[false, true]);
        expect(requests(), hasLength(2));
        requests().last.fail();
        time.elapse(Duration.zero);
        expect(tooLate(), <bool>[false, true]);
        expect(list().outdated, isTrue);

        time.elapse(const Duration(seconds: 55));
        expect(tooLate(), <bool>[true, true]);
        expect(requests(), hasLength(3));
        show(time, _orders(2, 1, status: OrderStatus.cancelled));
        time.elapse(const Duration(hours: 1));
        expect(requests(), hasLength(3));
      });
    });

    test('is what the last load said', () {
      timed((FakeTime time) {
        open();
        time.flushMicrotasks();
        show(time, <Order>[unpaid(1, 5)]);
        notifier().refresh();
        show(time, <Order>[unpaid(1, 9)]);
        time.elapse(const Duration(seconds: 8));
        expect(tooLate(), <bool>[false]);
        expect(requests(), hasLength(2));
      });
    });

    test('also ends on a next page, and while one is loading', () {
      timed((FakeTime time) {
        open();
        time.flushMicrotasks();
        show(time, <Order>[unpaid(3, 900)], hasMore: true);
        notifier().loadMore();
        time.flushMicrotasks();
        show(time, <Order>[unpaid(2, 5)], hasMore: true);
        notifier().loadMore();
        time.elapse(const Duration(seconds: 5));
        expect(tooLate(), <bool>[false, true]);
        expect(list().more.isLoading, isTrue);
      });
    });
  });

  group('orders that change in the app', () {
    test('a payment on the order page loads the list again', () async {
      final Order unpaid = _orders(1, 1, status: OrderStatus.pending).single;
      await open(<Order>[unpaid]);
      server.remembered['o-1'] = unpaid;
      container.listen(orderNotifierProvider('o-1'), (_, _) {});
      await pumpEventQueue();
      await server.last.answer(unpaid);
      expect(requests(), hasLength(1), reason: 'nothing is new');

      container.read(orderNotifierProvider('o-1').notifier).pay();
      await pumpEventQueue();
      await server.last.answer(_orders(1, 1, status: OrderStatus.paid).single);
      expect(requests(), hasLength(2));
    });
  });

  test('a cancellation on the order page loads the list again', () async {
    final Order unpaid = _orders(1, 1, status: OrderStatus.pending).single;
    await open(<Order>[unpaid]);
    server.remembered['o-1'] = unpaid;
    container.listen(orderNotifierProvider('o-1'), (_, _) {});
    await pumpEventQueue();
    await server.last.answer(unpaid);
    container.read(orderNotifierProvider('o-1').notifier).cancel();
    await server.last.answer(
      _orders(1, 1, status: OrderStatus.cancelled).single,
    );
    expect(requests(), hasLength(2));
  });

  group('another customer', () {
    test('sees nothing of an answer to the last one', () async {
      await open();
      login
        ..become(null)
        ..become(_sessionOf('bob'));
      await pumpEventQueue();
      expect(requests(), hasLength(2));
      await requests().first.answer(_orders(9, 9));
      expect(state().isLoading, isTrue);
      await requests().last.answer(_orders(1, 1));
      expect(ids(), <String>['o-1']);
    });

    test('nor of a next page or a live message', () async {
      await open(_orders(40, 21, status: OrderStatus.paid), true);
      notifier().loadMore();
      await pumpEventQueue();
      login.become(null);
      await pumpEventQueue();
      expect(feed.watched, isEmpty);
      await requests().last.answer(_orders(20, 1));
      expect(state().isLoading, isTrue);
      await notifier().refresh();
      expect(requests(), hasLength(2));
    });
  });

  test('a closed screen drops what is on its way', () async {
    await open(_orders(40, 21), true);
    notifier().refresh();
    final Future<void> more = notifier().loadMore();
    screen.close();
    await pumpEventQueue();
    await requests().last.answer(_orders(40, 21), hasMore: true);
    await more;
    expect(requests(), hasLength(2));
  });
}
