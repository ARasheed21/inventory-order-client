import 'package:app_telemetry/testing.dart';
import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_cart_repository.dart';
import '../support/fake_order_repository.dart';
import '../support/fake_product_repository.dart';

const Address _address = Address(
  street: 'Street 1',
  city: 'Cairo',
  country: 'EG',
);

Session _sessionOf(String username) => Session(
  userId: 'id-$username',
  username: username,
  role: Role.customer,
  accessToken: 'access',
  refreshToken: 'refresh',
  accessExpiresAt: DateTime.utc(2030),
);

void main() {
  late FakeAuthRepository login;
  late FakeCartRepository cart;
  late FakeOrderRepository orders;
  late FakeProductRepository shop;
  late RecordingAnalytics analytics;
  late ProviderContainer container;

  List<String> events() => <String>[
    for (final AnalyticsEvent event in analytics.events) '$event',
  ];

  setUp(() {
    login = FakeAuthRepository()..current = _sessionOf('alice');
    cart = FakeCartRepository();
    orders = FakeOrderRepository(cart);
    shop = FakeProductRepository()
      ..onFetch = (String id) async =>
          Right(productOf(int.parse(id.substring(2))));
    analytics = RecordingAnalytics();
    container = ProviderContainer(
      overrides: <Override>[
        analyticsProvider.overrideWithValue(analytics),
        authRepositoryProvider.overrideWithValue(login),
        cartRepositoryProvider.overrideWithValue(cart),
        orderRepositoryProvider.overrideWithValue(orders),
        orderFeedProvider.overrideWithValue(FakeOrderFeed()),
        paymentSheetProvider.overrideWithValue(const NoPaymentSheet()),
        productRepositoryProvider.overrideWithValue(shop),
      ],
    );
    addTearDown(container.dispose);
  });

  test('every event keeps the rules of the analytics service', () async {
    final RecordingAnalyticsSink sink = RecordingAnalyticsSink();
    final Telemetry telemetry = Telemetry(
      crashReports: false,
      analytics: true,
      analyticsSink: sink,
      console: const NoReporter(),
    );
    final List<ShopEvent> all = <ShopEvent>[
      const SignedUp(),
      const LoggedIn(),
      ProductViewed(productOf(1)),
      AddedToCart(productOf(1), 2),
      CheckoutBegun(const <String, int>{'p-1': 2, 'p-2': 1}),
      OrderPlaced(orderOf(const <int, int>{1: 2, 2: 1})),
      Purchased(orderOf(const <int, int>{1: 2})),
      const PaymentFailed(PaymentFailureReason.refused),
      const OrderCancelled(),
    ];
    all.forEach(telemetry.track);
    await telemetry.idle;
    expect(
      <String>[
        for (final RecordedEvent e in sink.events) '${e.name} ${e.parameters}',
      ],
      <String>[
        'sign_up {}',
        'login {}',
        'view_item {item_id: p-1}',
        'add_to_cart {item_id: p-1, quantity: 2, price: 1.0, currency: USD}',
        'begin_checkout {units: 3}',
        'order_placed {units: 3}',
        'purchase {value: 1.0, currency: USD}',
        'payment_failed {reason: refused}',
        'order_cancelled {}',
      ],
    );
  });

  test('without analytics, nothing is counted and nothing breaks', () {
    final ProviderContainer plain = ProviderContainer();
    addTearDown(plain.dispose);
    expect(plain.read(analyticsProvider), isA<NoAnalytics>());
  });

  group('login', () {
    Future<void> logIn() => container
        .read(authNotifierProvider.notifier)
        .login(username: 'alice', password: 'pw');

    test('counts once the server accepted it', () async {
      container.listen(authNotifierProvider, (_, _) {});
      login.onAuthenticate = () async => const Left(NetworkFailure());
      await logIn();
      expect(events(), isEmpty);

      login.onAuthenticate = () async => Right(_sessionOf('alice'));
      await logIn();
      expect(events(), <String>['login']);
    });

    test('a registration is not also a login', () async {
      container.listen(authNotifierProvider, (_, _) {});
      login.onAuthenticate = () async => Right(_sessionOf('alice'));
      await container
          .read(authNotifierProvider.notifier)
          .register(username: 'alice', email: 'a@example.com', password: 'pw');
      expect(events(), <String>['sign_up']);
    });
  });

  group('a product page', () {
    test('counts once, with what the list knew', () async {
      shop.remembered['p-1'] = productOf(1);
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      await pumpEventQueue();
      await container.read(productNotifierProvider('p-1').notifier).refresh();
      expect(events(), <String>['view_item {item_id: p-1}']);
    });

    test('counts only when there is a product to see', () async {
      shop.onFetch = (_) async => const Left(NetworkFailure());
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      await pumpEventQueue();
      expect(events(), isEmpty);

      shop.onFetch = (_) async => Right(productOf(1));
      await container.read(productNotifierProvider('p-1').notifier).refresh();
      expect(events(), <String>['view_item {item_id: p-1}']);
    });
  });

  group('adding to the cart', () {
    const String added =
        'add_to_cart {item_id: p-1, quantity: 2, price: 1.0, currency: USD}';

    Future<Failure?> add() =>
        container.read(cartNotifierProvider.notifier).add(productOf(1), 2);

    setUp(() async {
      container.listen(cartNotifierProvider, (_, _) {});
      await pumpEventQueue();
    });

    test('counts what the server confirmed', () async {
      expect(await add(), isNull);
      expect(events(), <String>[added]);
    });

    test('a refusal is not counted', () async {
      cart.changeRefusal = const ServerFailure();
      expect(await add(), isNotNull);
      expect(events(), isEmpty);
    });

    test('a lost reply still counts', () async {
      cart.losesReplies = true;
      expect(await add(), isNull);
      expect(events(), <String>[added]);
    });

    test('trying again after a lost connection counts once', () async {
      cart.losesConnection = true;
      expect(await add(), isNotNull);
      expect(events(), isEmpty);

      cart
        ..losesConnection = false
        ..refusal = null;
      expect(await add(), isNull);
      expect(events(), <String>[added]);
    });

    test('an answer for the login before is not counted', () async {
      cart.hold();
      final Future<Failure?> adding = add();
      await pumpEventQueue();
      login.become(_sessionOf('bob'));
      container.read(cartNotifierProvider);
      await cart.release();
      await adding;
      expect(events(), isEmpty);
    });
  });

  group('checkout', () {
    Future<Either<Failure, Order>> checkOut() =>
        container.read(cartNotifierProvider.notifier).checkOut(_address);

    setUp(() async {
      cart
        ..put(1, 2)
        ..put(2, 1);
      container.listen(cartNotifierProvider, (_, _) {});
      await pumpEventQueue();
    });

    test('counts the order', () async {
      await checkOut();
      expect(events(), <String>['order_placed {units: 3}']);
    });

    test('a refusal is not counted', () async {
      orders.refusal = const ServerFailure();
      expect((await checkOut()).isLeft(), isTrue);
      expect(events(), isEmpty);
    });

    test('an order that is found on the second try counts once', () async {
      orders.losesConnection = true;
      expect((await checkOut()).isLeft(), isTrue);
      expect(events(), isEmpty);

      cart.refusal = null;
      expect((await checkOut()).isRight(), isTrue);
      expect(events(), <String>['order_placed {units: 3}']);
    });
  });

  group('an order', () {
    const String bought = 'purchase {value: 1.0, currency: USD}';

    Order having(OrderStatus status) =>
        orderOf(const <int, int>{1: 2}, status: status);
    OrderNotifier notifier() =>
        container.read(orderNotifierProvider('o-1').notifier);

    Future<void> open(Order order) async {
      container.listen(orderNotifierProvider('o-1'), (_, _) {});
      await pumpEventQueue();
      await orders.last.answer(order);
    }

    test('counts as bought when the server says it is paid', () async {
      await open(having(OrderStatus.pending));
      final Future<void> paying = notifier().pay();
      await pumpEventQueue();
      expect(events(), isEmpty);
      await orders.last.answer(having(OrderStatus.paid));
      await paying;
      expect(events(), <String>[bought]);

      final Future<void> refreshing = notifier().refresh();
      await orders.last.answer(having(OrderStatus.shipped));
      await refreshing;
      expect(events(), <String>[bought]);
    });

    test('that was paid before is not counted again', () async {
      await open(having(OrderStatus.paid));
      expect(events(), isEmpty);
    });

    test('a refused payment says so', () async {
      await open(having(OrderStatus.pending));
      final Future<void> paying = notifier().pay();
      await pumpEventQueue();
      await orders.last.fail(const ServerFailure());
      await orders.last.answer(having(OrderStatus.pending));
      await paying;
      expect(events(), <String>['payment_failed {reason: refused}']);
    });

    test('a payment without an answer may still turn out well', () async {
      await open(having(OrderStatus.pending));
      final Future<void> paying = notifier().pay();
      await pumpEventQueue();
      await orders.last.fail();
      await orders.last.fail();
      await paying;
      expect(events(), <String>['payment_failed {reason: unknown}']);

      final Future<void> refreshing = notifier().refresh();
      await orders.last.answer(having(OrderStatus.paid));
      await refreshing;
      expect(events().last, bought);
    });

    test('a payment whose reply was lost has not failed', () async {
      await open(having(OrderStatus.pending));
      final Future<void> paying = notifier().pay();
      await pumpEventQueue();
      await orders.last.fail();
      await orders.last.answer(having(OrderStatus.paid));
      await paying;
      expect(events(), <String>[bought]);
    });

    test('counts as cancelled only when the customer did it', () async {
      await open(having(OrderStatus.pending));
      final Future<void> cancelling = notifier().cancel();
      await orders.last.answer(having(OrderStatus.cancelled));
      await cancelling;
      expect(events(), <String>['order_cancelled']);
    });

    test('an order that expired was not cancelled by the customer', () async {
      await open(having(OrderStatus.pending));
      final Future<void> refreshing = notifier().refresh();
      await orders.last.answer(having(OrderStatus.cancelled));
      await refreshing;
      expect(events(), isEmpty);
    });

    test('nothing is counted for the login before', () async {
      await open(having(OrderStatus.pending));
      final OrderRequest first = orders.last;
      final Future<void> paying = notifier().pay();
      await pumpEventQueue();
      expect(orders.last, isNot(first));
      final OrderRequest payment = orders.last;
      login.become(_sessionOf('bob'));
      container.read(orderNotifierProvider('o-1'));
      await payment.answer(having(OrderStatus.paid));
      await paying;
      expect(events(), isEmpty);
    });
  });
}
