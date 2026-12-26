import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/fake_cart_repository.dart';
import '../../support/fake_order_repository.dart';
import '../../support/fake_product_repository.dart';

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
  late FakeCartRepository server;
  late FakeOrderRepository orders;
  late Map<String, Product> products;
  late ProviderContainer container;

  CartNotifier notifier() => container.read(cartNotifierProvider.notifier);
  Cart cart() => container.read(cartNotifierProvider).dataOrNull!;
  Future<Either<Failure, Order>> checkOut() => notifier().checkOut(_address);
  Order placed(Either<Failure, Order> result) =>
      result.getOrElse((Failure f) => fail('expected an order, got $f'));
  Failure refused(Either<Failure, Order> result) =>
      result.getLeft().getOrElse(() => fail('expected a failure'));

  setUp(() async {
    login = FakeAuthRepository()..current = _sessionOf('alice');
    server = FakeCartRepository()
      ..put(1, 2)
      ..put(2, 1);
    orders = FakeOrderRepository(server);
    products = <String, Product>{
      for (int n = 1; n <= 3; n++) 'p-$n': productOf(n),
    };
    container = ProviderContainer(
      overrides: <Override>[
        authRepositoryProvider.overrideWithValue(login),
        cartRepositoryProvider.overrideWithValue(server),
        orderRepositoryProvider.overrideWithValue(orders),
        productRepositoryProvider.overrideWithValue(
          FakeProductRepository()
            ..onFetch = (String id) async => products[id] == null
                ? const Left(NotFoundFailure())
                : Right(products[id]!),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(cartNotifierProvider, (_, _) {});
    await pumpEventQueue();
  });

  test('orders the cart, which is empty afterwards', () async {
    final Order order = placed(await checkOut());
    expect(order.units, <String, int>{'p-1': 2, 'p-2': 1});
    expect(cart().lines, isEmpty);
  });

  test('waits for quantity changes that are on their way', () async {
    server.hold();
    final Future<Failure?> change = notifier().setQuantity('i-1', 4);
    final Future<Either<Failure, Order>> ordering = checkOut();
    await server.release();
    expect(await change, isNull);
    expect(placed(await ordering).units['p-1'], 4);
  });

  test('orders nothing when a change before it was refused', () async {
    server
      ..hold()
      ..changeRefusal = const ServerFailure();
    final Future<Failure?> change = notifier().setQuantity('i-1', 4);
    final Future<Either<Failure, Order>> ordering = checkOut();
    await server.release();
    expect(await change, isA<ServerFailure>());
    expect(
      refused(await ordering).userMessage,
      AppStrings.checkout.cartChanged,
    );
    expect(orders.checkouts, 0);
  });

  test('does not send a cart that cannot be ordered', () async {
    server.put(9, 1);
    await notifier().refresh();
    expect(
      refused(await checkOut()).userMessage,
      AppStrings.checkout.unavailable,
    );
    expect(orders.checkouts, 0);
  });

  test('shows what became short when the server refuses', () async {
    products['p-1'] = productOf(1, available: 1);
    orders.refusal = const ConflictFailure(message: 'Insufficient p-1');
    expect(
      refused(await checkOut()).userMessage,
      AppStrings.checkout.unavailable,
    );
    expect(cart().lines.first.isShort, isTrue);
  });

  test('says so when the cart changed on another device', () async {
    orders.refusal = const ConflictFailure(message: 'technical');
    server.put(3, 1);
    expect(
      refused(await checkOut()).userMessage,
      AppStrings.checkout.cartChanged,
    );
    expect(cart().lines, hasLength(3));
  });

  test('a collision on the server can be tried again', () async {
    orders.refusal = const ConflictFailure(message: 'technical');
    expect(refused(await checkOut()).userMessage, StringsError.conflict);
    orders.refusal = null;
    placed(await checkOut());
  });

  test('finds the order when only the reply was lost', () async {
    orders.losesReplies = true;
    expect(placed(await checkOut()).id, 'o-1');
    expect(cart().lines, isEmpty);
    expect(orders.checkouts, 1);
  });

  test('trying again after a lost connection does not order twice', () async {
    orders.losesConnection = true;
    expect(refused(await checkOut()), isA<NetworkFailure>());
    expect(cart().lines, hasLength(2));

    server.refusal = null;
    expect(placed(await checkOut()).id, 'o-1');
    expect(orders.placed, hasLength(1));
    expect(cart().lines, isEmpty);
  });

  test('an order that was placed loads the open list again', () async {
    container.listen(orderListNotifierProvider, (_, _) {});
    await pumpEventQueue();
    await orders.listRequests.single.answer(<Order>[]);
    placed(await checkOut());
    expect(orders.listRequests, hasLength(2));
  });

  test('a lost order can be found after the cart was loaded again', () async {
    orders.losesConnection = true;
    await checkOut();
    server.refusal = null;
    await notifier().refresh();
    expect(cart().lines, isEmpty);
    container.listen(unpaidOrderProvider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(unpaidOrderProvider).dataOrNull?.id, 'o-1');
  });

  test('can still find the order when only that failed', () async {
    orders
      ..losesReplies = true
      ..newestFailure = const NetworkFailure();
    expect(refused(await checkOut()), isA<NetworkFailure>());
    orders.newestFailure = null;
    expect(placed(await checkOut()).id, 'o-1');
    expect(orders.placed, hasLength(1));
  });

  test('does not take an older order for this one', () async {
    orders.placed.add(orderOf(<int, int>{3: 1}, id: 'o-old'));
    server.stored = <CartItem>[];
    expect(
      refused(await checkOut()).userMessage,
      AppStrings.checkout.cartEmptied,
    );
    expect(cart().lines, isEmpty);
  });

  test('an answer after a logout changes nothing for the next one', () async {
    server.hold();
    final Future<Failure?> change = notifier().setQuantity('i-1', 4);
    final Future<Either<Failure, Order>> ordering = checkOut();
    login
      ..become(null)
      ..become(_sessionOf('bob'));
    await pumpEventQueue();
    await server.release();
    await change;
    expect(refused(await ordering), isA<AuthenticationFailure>());
    expect(orders.checkouts, 0);
  });
}
