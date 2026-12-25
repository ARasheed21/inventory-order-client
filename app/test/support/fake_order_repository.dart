import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;

import 'fake_cart_repository.dart';

Order orderOf(
  Map<int, int> units, {
  OrderStatus status = OrderStatus.pending,
  int secondsToPay = 900,
}) => Order(
  id: 'o-1',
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
  total: Money.tryParse('7.00', 'USD'),
  address: const Address(street: 'Tahrir 1', city: 'Cairo', country: 'EG'),
  secondsToPay: status == OrderStatus.pending ? secondsToPay : 0,
);

/// One order in memory, made from [cart] like on the server.
final class FakeOrderRepository implements OrderRepository {
  FakeOrderRepository([FakeCartRepository? cart])
    : _cart = cart ?? FakeCartRepository();

  final FakeCartRepository _cart;

  /// The only order there is.
  Order? stored;

  /// While set, everything is refused with this.
  Failure? refusal;

  /// While set, only checkout, payment and cancellation are refused.
  Failure? changeRefusal;

  /// While set, checkout, payment and cancellation wait for it.
  Completer<void>? gate;

  Address? address;

  /// Every request, such as `pay`.
  final List<String> calls = <String>[];

  /// Moves the order on, as something else on the server would.
  void become(OrderStatus status, {int secondsToPay = 900}) => stored = orderOf(
    <int, int>{
      for (final OrderLine line in stored!.lines)
        int.parse(line.productId.substring(2)): line.quantity,
    },
    status: status,
    secondsToPay: secondsToPay,
  );

  Future<Either<Failure, Order>> _change(
    String call,
    void Function() act,
  ) async {
    calls.add(call);
    await gate?.future;
    final Failure? failure = refusal ?? changeRefusal;
    if (failure != null) return Left(failure);
    act();
    return Right(stored!);
  }

  @override
  Future<Either<Failure, Order>> checkOut(Address address) =>
      _change('checkout', () {
        this.address = address;
        stored = orderOf(Map<int, int>.of(_cart.units));
        _cart.units.clear();
      });

  @override
  Future<Either<Failure, Order>> pay(String id) =>
      _change('pay', () => become(OrderStatus.paid));

  @override
  Future<Either<Failure, Order>> cancel(String id) =>
      _change('cancel', () => become(OrderStatus.cancelled));

  @override
  Future<Either<Failure, Order>> fetch(String id) async {
    calls.add('fetch');
    if (refusal case final Failure failure) return Left(failure);
    final Order? order = stored;
    return order == null || order.id != id
        ? const Left(NotFoundFailure())
        : Right(order);
  }

  @override
  Future<Either<Failure, Order?>> newestUnpaid() async =>
      Right(stored?.status == OrderStatus.pending ? stored : null);

  @override
  Order? known(String id) => null;

  @override
  Future<Either<Failure, List<OrderSummary>>> listOrders() =>
      throw UnimplementedError();
}

final class FakeOrderFeed implements OrderFeed {
  final StreamController<OrderSignal> _signals =
      StreamController<OrderSignal>.broadcast();

  bool get isWatched => _signals.hasListener;

  void hint(OrderEvent event) =>
      _signals.add(OrderHint(orderId: 'o-1', event: event));

  @override
  Stream<OrderSignal> watch({String? orderId}) => _signals.stream;
}
