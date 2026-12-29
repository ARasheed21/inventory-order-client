import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart' hide Order;

import 'fake_cart_repository.dart';

Order orderOf(
  Map<int, int> units, {
  OrderStatus status = OrderStatus.pending,
  int secondsToPay = 900,
  String id = 'o-1',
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
  total: Money.tryParse('7.00', 'USD'),
  address: const Address(
    recipientName: 'Mona Ali',
    phone: '01001234567',
    street: 'Tahrir 1',
    city: 'Cairo',
    country: 'EG',
  ),
  secondsToPay: status == OrderStatus.pending ? secondsToPay : 0,
  placedAt: DateTime(2026, 12, 25, 18, 5).toUtc(),
);

/// One order in memory, made from [cart] like on the server.
final class FakeOrderRepository implements OrderRepository {
  FakeOrderRepository([FakeCartRepository? cart])
    : _cart = cart ?? FakeCartRepository();

  final FakeCartRepository _cart;

  /// The newest order, and the only one that changes.
  Order? stored;

  /// All others, newest first.
  List<Order> older = <Order>[];

  /// While set, only timelines are refused.
  Failure? timelineRefusal;

  /// While set, only pages after the first are refused.
  Failure? nextPageRefusal;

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

  /// How payments are taken.
  PaymentSession session = const SimulatedPayment();

  @override
  Future<Either<Failure, PaymentSession>> startPayment(String id) async {
    calls.add('start payment');
    final Failure? failure = refusal ?? changeRefusal;
    return failure == null ? Right(session) : Left(failure);
  }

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

  /// What is on the phone, newest first.
  List<Order> onPhone = <Order>[];

  @override
  Future<List<Order>> saved() async => onPhone;

  @override
  Order? known(String id) => null;

  @override
  Future<Either<Failure, OrderPage>> list({int page = 0}) async {
    calls.add('list $page');
    final Failure? failure = refusal ?? (page > 0 ? nextPageRefusal : null);
    if (failure != null) return Left(failure);
    final List<Order> all = <Order>[?stored, ...older];
    final int end = (page + 1) * OrderRepository.pageSize;
    return Right(
      OrderPage(
        orders: all
            .skip(page * OrderRepository.pageSize)
            .take(OrderRepository.pageSize)
            .toList(),
        hasMore: end < all.length,
      ),
    );
  }

  /// An hour lies between two steps.
  @override
  Future<Either<Failure, List<OrderStep>>> timeline(String id) async {
    calls.add('timeline');
    if (refusal ?? timelineRefusal case final Failure failure) {
      return Left(failure);
    }
    final List<OrderStatus> statuses = switch (stored!.status) {
      OrderStatus.cancelled => <OrderStatus>[
        OrderStatus.pending,
        OrderStatus.cancelled,
      ],
      final OrderStatus status => OrderStatus.values.sublist(
        0,
        status.index + 1,
      ),
    };
    return Right(<OrderStep>[
      for (final (int hours, OrderStatus status) in statuses.indexed)
        OrderStep(
          status: status,
          at: DateTime(2026, 12, 25, 18 + hours, 5).toUtc(),
        ),
    ]);
  }
}

/// A checkout screen that closes at once with [result].
final class FakePaymentSheet implements PaymentSheet {
  PaymentSheetResult result = PaymentSheetResult.completed;

  /// Runs while it is open.
  void Function()? onOpen;

  @override
  Future<PaymentSheetResult> open(SheetPayment payment) async {
    onOpen?.call();
    return result;
  }
}

final class FakeOrderFeed implements OrderFeed {
  final StreamController<OrderSignal> _signals =
      StreamController<OrderSignal>.broadcast();

  /// The orders that are watched now.
  final List<String?> watched = <String?>[];

  void hint(OrderEvent event) =>
      _signals.add(OrderHint(orderId: 'o-1', event: event));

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
