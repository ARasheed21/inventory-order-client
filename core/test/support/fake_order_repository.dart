import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;

import 'fake_cart_repository.dart';

Order orderOf(
  Map<int, int> units, {
  String id = 'o-1',
  OrderStatus status = OrderStatus.pending,
  int secondsToPay = 900,
}) => Order(
  id: id,
  status: status,
  lines: <OrderLine>[
    for (final MapEntry<int, int>(:int key, :int value) in units.entries)
      OrderLine(
        productId: 'p-$key',
        name: 'Product $key',
        quantity: value,
        unitPrice: Money.tryParse('$key.00', 'USD'),
      ),
  ],
  total: Money.tryParse('1.00', 'USD'),
  address: null,
  secondsToPay: status == OrderStatus.pending ? secondsToPay : 0,
);

/// One request about an order; the test decides when it is answered.
final class OrderRequest {
  OrderRequest(this.call);

  /// Such as `pay o-1`.
  final String call;
  final Completer<Either<Failure, Order>> _answer =
      Completer<Either<Failure, Order>>();

  Future<void> answer(Order order) => _complete(Right(order));

  Future<void> fail([Failure failure = const NetworkFailure()]) =>
      _complete(Left(failure));

  Future<void> _complete(Either<Failure, Order> result) async {
    _answer.complete(result);
    await Future<void>.delayed(Duration.zero);
  }
}

/// Checks out [cart] like the server. Other requests wait for the test.
final class FakeOrderRepository implements OrderRepository {
  FakeOrderRepository([FakeCartRepository? cart])
    : _cart = cart ?? FakeCartRepository();

  final FakeCartRepository _cart;
  final List<OrderRequest> requests = <OrderRequest>[];
  final Map<String, Order> remembered = <String, Order>{};

  /// What the server made of carts, oldest first.
  final List<Order> placed = <Order>[];
  int checkouts = 0;

  /// While set, checkout is refused with this and changes nothing.
  Failure? refusal;

  /// While set, the order is made, but the reply does not arrive.
  bool losesReplies = false;

  /// Like [losesReplies], and the connection is gone afterwards.
  bool losesConnection = false;

  Failure? newestFailure;

  OrderRequest get last => requests.last;

  @override
  Future<Either<Failure, Order>> checkOut(Address address) async {
    checkouts++;
    _cart.calls.add('checkout');
    if (refusal case final Failure failure) return Left(failure);
    if (_cart.refusal case final Failure failure) return Left(failure);
    if (_cart.stored.isEmpty) return const Left(ConflictFailure());
    final Order order = orderOf(<int, int>{
      for (final CartItem item in _cart.stored)
        int.parse(item.productId.substring(2)): item.quantity,
    }, id: 'o-${placed.length + 1}');
    placed.add(order);
    _cart.stored = <CartItem>[];
    if (losesConnection) _cart.refusal = const NetworkFailure();
    return losesReplies || losesConnection
        ? const Left(NetworkFailure())
        : Right(order);
  }

  @override
  Future<Either<Failure, Order?>> newestUnpaid() async =>
      newestFailure == null ? Right(placed.lastOrNull) : Left(newestFailure!);

  Future<Either<Failure, Order>> _ask(String call) {
    final OrderRequest request = OrderRequest(call);
    requests.add(request);
    return request._answer.future;
  }

  @override
  Future<Either<Failure, Order>> fetch(String id) => _ask('fetch $id');

  @override
  Future<Either<Failure, Order>> pay(String id) => _ask('pay $id');

  @override
  Future<Either<Failure, Order>> cancel(String id) => _ask('cancel $id');

  @override
  Order? known(String id) => remembered[id];

  @override
  Future<Either<Failure, List<OrderSummary>>> listOrders() =>
      throw UnimplementedError();
}

final class FakeOrderFeed implements OrderFeed {
  final StreamController<OrderSignal> _signals =
      StreamController<OrderSignal>.broadcast();

  /// The orders that are watched now.
  final List<String?> watched = <String?>[];

  Future<void> send(OrderSignal signal) async {
    _signals.add(signal);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> hint(OrderEvent event, {String orderId = 'o-1'}) =>
      send(OrderHint(orderId: orderId, event: event));

  @override
  Stream<OrderSignal> watch({String? orderId}) => Stream<OrderSignal>.multi((
    MultiStreamController<OrderSignal> out,
  ) {
    watched.add(orderId);
    final StreamSubscription<OrderSignal> all = _signals.stream.listen(out.add);
    out.onCancel = () {
      watched.remove(orderId);
      return all.cancel();
    };
  });
}
