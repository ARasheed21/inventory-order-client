import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/fake_product_repository.dart';

/// The lists of products and orders with data on the phone.
void main() {
  late ProviderContainer container;

  group('the shop', () {
    late FakeProductRepository repository;

    setUp(() {
      repository = FakeProductRepository()
        ..onPhone = <Product>[productOf(1), productOf(2), productOf(12)];
      container = ProviderContainer(
        overrides: <Override>[
          productRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> open() async {
      container.listen(catalogNotifierProvider, (_, _) {});
      await pumpEventQueue();
    }

    AsyncState<Catalog> state() => container.read(catalogNotifierProvider);
    List<String> shown() => <String>[
      for (final Product p in state().dataOrNull!.products) p.id,
    ];
    bool outdated() => state().dataOrNull!.outdated;
    Future<void> noConnection() =>
        repository.requests.last.answer(const Left(NetworkFailure()));

    test('shows what is on the phone until the server answers', () async {
      await open();
      expect(shown(), <String>['p-1', 'p-2', 'p-12']);
      expect(outdated(), isFalse);

      await repository.requests.single.answer(pageOf(3, 4, hasMore: true));
      expect(shown(), <String>['p-3', 'p-4']);
      expect(state().dataOrNull!.more, const AsyncState<bool>.data(true));
    });

    test('marks it as outdated when there is no answer', () async {
      await open();
      await noConnection();
      expect(shown(), <String>['p-1', 'p-2', 'p-12']);
      expect(outdated(), isTrue);

      // There is no next page to ask for.
      await container.read(catalogNotifierProvider.notifier).loadMore();
      expect(repository.requests, hasLength(1));

      final Future<Failure?> refresh = container
          .read(catalogNotifierProvider.notifier)
          .refresh();
      expect(outdated(), isTrue, reason: 'nothing new is known yet');
      await repository.requests.last.answer(pageOf(3, 4));
      expect(await refresh, isNull);
      expect(shown(), <String>['p-3', 'p-4']);
      expect(outdated(), isFalse);
    });

    test('also when the failure is faster than the phone', () async {
      final Completer<void> slow = Completer<void>();
      repository.beforeSaved = slow.future;
      await open();
      await noConnection();
      expect(state().isLoading, isTrue);

      slow.complete();
      await pumpEventQueue();
      expect(shown(), hasLength(3));
      expect(outdated(), isTrue);
    });

    test('an answer is not replaced by what is on the phone', () async {
      final Completer<void> slow = Completer<void>();
      repository.beforeSaved = slow.future;
      await open();
      await repository.requests.single.answer(pageOf(3, 4));
      slow.complete();
      await pumpEventQueue();
      expect(shown(), <String>['p-3', 'p-4']);
    });

    test('an empty shop stays empty', () async {
      final Completer<void> slow = Completer<void>();
      repository.beforeSaved = slow.future;
      await open();
      await repository.requests.single.answer(pageOf(1, 0));
      slow.complete();
      await pumpEventQueue();
      expect(shown(), isEmpty);
    });

    test('searches on the phone, and does not mix up searches', () async {
      await open();
      final Completer<void> slow = Completer<void>();
      repository.beforeSaved = slow.future;
      container.read(catalogFilterProvider.notifier).search('product 1');
      await pumpEventQueue();
      repository.beforeSaved = null;
      container.read(catalogFilterProvider.notifier).search('product 2');
      await pumpEventQueue();
      slow.complete();
      await pumpEventQueue();
      expect(shown(), <String>['p-2']);
      await noConnection();
      expect(shown(), <String>['p-2']);
      expect(outdated(), isTrue);
    });

    test('says what is wrong when nothing on the phone matches', () async {
      await open();
      container.read(catalogFilterProvider.notifier).search('chair');
      await pumpEventQueue();
      expect(state().isLoading, isTrue, reason: 'the server may find one');
      await noConnection();
      expect(state(), const AsyncState<Catalog>.error(NetworkFailure()));
    });

    test('a list that cannot be refreshed is outdated', () async {
      repository.onPhone = <Product>[];
      await open();
      await repository.requests.last.answer(pageOf(1, 2, hasMore: true));
      unawaited(container.read(catalogNotifierProvider.notifier).refresh());
      await noConnection();
      expect(outdated(), isTrue);

      // Another page and a changed product say nothing about the others.
      unawaited(container.read(catalogNotifierProvider.notifier).loadMore());
      await pumpEventQueue();
      expect(outdated(), isTrue);
      await repository.requests.last.answer(pageOf(3, 4));
      expect(shown(), hasLength(4));
      container.read(catalogNotifierProvider.notifier).update('p-1', null);
      expect(shown(), hasLength(3));
      expect(outdated(), isTrue);
    });

    test('offers the categories on the phone', () async {
      container.listen(categoriesNotifierProvider, (_, _) {});
      await pumpEventQueue();
      expect(container.read(categoriesNotifierProvider).dataOrNull, <String>[
        'Lighting',
      ]);
    });
  });

  group('the orders', () {
    late FakeAuthRepository login;
    late FakeOrderRepository server;
    late FakeOrderFeed feed;

    setUp(() {
      login = FakeAuthRepository()..current = _sessionOf('alice');
      server = FakeOrderRepository()
        ..onPhone = <Order>[
          for (int i = 30; i > 1; i--)
            orderOf(
              <int, int>{1: 1},
              id: 'o-$i',
              status: OrderStatus.delivered,
            ),
          orderOf(<int, int>{1: 1}, id: 'o-1', secondsToPay: 1),
        ];
      feed = FakeOrderFeed();
      container = ProviderContainer(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(login),
          orderRepositoryProvider.overrideWithValue(server),
          orderFeedProvider.overrideWithValue(feed),
        ],
      );
      addTearDown(container.dispose);
    });

    Future<void> open() async {
      container.listen(orderListNotifierProvider, (_, _) {});
      await pumpEventQueue();
    }

    AsyncState<OrderList> state() => container.read(orderListNotifierProvider);
    OrderList list() => state().dataOrNull!;

    test('shows those on the phone until the server answers', () async {
      await open();
      expect(list().orders, hasLength(30));
      expect(list().outdated, isFalse);
      expect(list().more, const AsyncState<bool>.data(false));

      // One page is enough, although more are shown.
      await server.listRequests.single.answer(<Order>[
        orderOf(<int, int>{1: 1}, id: 'o-31', status: OrderStatus.paid),
      ], hasMore: true);
      expect(server.listRequests, hasLength(1));
      expect(list().orders.single.id, 'o-31');
      expect(list().more, const AsyncState<bool>.data(true));
    });

    test('marks them as outdated when there is no answer', () async {
      await open();
      await server.listRequests.last.fail();
      expect(list().orders, hasLength(30));
      expect(list().outdated, isTrue);

      // It still does not know how many there are.
      unawaited(container.read(orderListNotifierProvider.notifier).refresh());
      await pumpEventQueue();
      await server.listRequests.last.answer(<Order>[
        orderOf(<int, int>{1: 1}, id: 'o-31'),
      ], hasMore: true);
      expect(server.listRequests, hasLength(2));
      expect(list().outdated, isFalse);
    });

    test('loads by itself when the connection is back', () async {
      server.onPhone = <Order>[
        orderOf(<int, int>{1: 1}, status: OrderStatus.delivered),
      ];
      await open();
      await server.listRequests.last.fail();
      await feed.send(const OrderFeedConnected());
      await pumpEventQueue();
      expect(server.listRequests, hasLength(2));
      await server.listRequests.last.answer(<Order>[]);
      expect(list().orders, isEmpty);
      expect(feed.watched, isEmpty);
    });

    test('also when it was lost later and all orders are finished', () async {
      await open();
      final List<Order> finished = <Order>[
        orderOf(<int, int>{1: 1}, status: OrderStatus.delivered),
      ];
      await server.listRequests.last.answer(finished);
      expect(feed.watched, isEmpty);

      unawaited(container.read(orderListNotifierProvider.notifier).refresh());
      await pumpEventQueue();
      await server.listRequests.last.fail();
      expect(list().outdated, isTrue);

      await feed.send(const OrderFeedConnected());
      await pumpEventQueue();
      expect(server.listRequests, hasLength(3));
      await server.listRequests.last.answer(finished);
      expect(list().outdated, isFalse);
      expect(feed.watched, isEmpty);
    });

    test('makes up nothing about the time to pay', () async {
      server.onPhone = <Order>[
        orderOf(<int, int>{1: 1}, secondsToPay: 1),
      ];
      await open();
      await server.listRequests.last.fail();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(list().orders.single.isTooLateToPay, isFalse);
      expect(server.listRequests, hasLength(1));
    });

    test('an answer is not replaced by what is on the phone', () async {
      final Completer<void> slow = Completer<void>();
      server.beforeSaved = slow.future;
      await open();
      await server.listRequests.single.answer(<Order>[]);
      slow.complete();
      await pumpEventQueue();
      expect(list().orders, isEmpty);
    });

    test('the next customer does not see them', () async {
      final Completer<void> slow = Completer<void>();
      server.beforeSaved = slow.future;
      await open();
      server
        ..beforeSaved = null
        ..onPhone = <Order>[];
      login.become(_sessionOf('bob'));
      await pumpEventQueue();
      slow.complete();
      await pumpEventQueue();
      expect(state().isLoading, isTrue);
      await server.listRequests.last.fail();
      expect(state(), const AsyncState<OrderList>.error(NetworkFailure()));
    });
  });
}

Session _sessionOf(String username) => Session(
  userId: 'id-$username',
  username: username,
  role: Role.customer,
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);
