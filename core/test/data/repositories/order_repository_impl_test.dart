import 'package:core/core.dart';
import 'package:core/data/repositories/order_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:test/test.dart';

import '../../support/fake_backend.dart';

const Map<String, Object?> _order = <String, Object?>{
  'id': 'o-1',
  'customerId': 'alice',
  'status': 'PENDING',
  'totalAmount': 108.9,
  'currency': 'USD',
  'createdAt': '2026-12-25T18:00:00Z',
  'reservedUntil': '2026-12-25T18:15:00Z',
  'reservationSecondsRemaining': 893,
  'items': <Object?>[
    <String, Object?>{
      'productId': 'p-1',
      'productName': 'Desk Lamp',
      'sku': 'p-1',
      'quantity': 2,
      'unitPrice': 45.0,
    },
  ],
  'shippingAddress': <String, Object?>{
    'street': 'Tahrir Street 1',
    'city': 'Cairo',
    'state': null,
    'postalCode': '11511',
    'country': 'EG',
  },
};

T _right<T>(Either<Failure, T> result) =>
    result.getOrElse((Failure f) => fail('expected an answer, got $f'));

void main() {
  late FakeBackend backend;
  late OrderRepositoryImpl orders;

  setUp(() {
    backend = FakeBackend();
    orders = OrderRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
        ..httpClientAdapter = backend,
      cache: InMemoryReadCache(),
    );
  });

  test('reads the orders from the page the contract describes', () async {
    backend.on(
      'GET /api/orders',
      (_) => const Reply(200, <String, Object?>{
        'content': <Object?>[
          <String, Object?>{'id': 'o-1', 'status': 'PAID', 'totalAmount': 12.5},
        ],
        'total': 1,
        'page': 0,
        'size': 20,
      }),
    );

    final List<OrderSummary> list = (await orders.listOrders()).getOrElse(
      (_) => fail('expected orders'),
    );

    expect(list.single.id, 'o-1');
    expect(list.single.status, 'PAID');
    expect(list.single.total, 12.5);
  });

  test('shows the last known orders when the connection fails', () async {
    backend.on(
      'GET /api/orders',
      (_) => const Reply(200, <String, Object?>{
        'content': <Object?>[
          <String, Object?>{'id': 'o-1', 'status': 'PAID', 'totalAmount': 1},
        ],
      }),
    );
    await orders.listOrders();
    backend.on('GET /api/orders', (_) => offline());

    final List<OrderSummary> list = (await orders.listOrders()).getOrElse(
      (_) => fail('expected cached orders'),
    );
    expect(list.single.id, 'o-1');
  });

  void expectTheOrder(Order order) {
    expect(order.id, 'o-1');
    expect(order.status, OrderStatus.pending);
    expect(order.total!.amount, '108.90');
    expect(order.secondsToPay, 893);
    expect(order.address!.street, 'Tahrir Street 1');
    expect(order.address!.state, isNull);
    final OrderLine line = order.lines.single;
    expect(line.productId, 'p-1');
    expect(line.name, 'Desk Lamp');
    expect(line.quantity, 2);
    expect(line.total!.amount, '90.00');
  }

  test('orders the cart, delivered to an address', () async {
    backend.on('POST /api/cart/checkout', (_) => const Reply(201, _order));
    final Address address = Address.validate(
      street: 'Tahrir Street 1',
      city: 'Cairo',
      postalCode: '11511',
      country: 'EG',
    ).getOrElse((_) => fail('valid'));

    expect(orders.known('o-1'), isNull);
    expectTheOrder(_right(await orders.checkOut(address)));
    expect(backend.requests.single.body, <String, Object?>{
      'shippingAddress': <String, Object?>{
        'street': 'Tahrir Street 1',
        'city': 'Cairo',
        'postalCode': '11511',
        'country': 'EG',
      },
    });
    expectTheOrder(orders.known('o-1')!);
  });

  test('reads, pays and cancels one order', () async {
    backend
      ..on('GET /api/orders/o-1', (_) => const Reply(200, _order))
      ..on(
        'POST /api/orders/o-1/payment',
        (_) => Reply(200, <String, Object?>{..._order, 'status': 'PAID'}),
      )
      ..on(
        'POST /api/orders/o-1/cancel',
        (_) => Reply(200, <String, Object?>{
          ..._order,
          'status': 'CANCELLED',
          'reservationSecondsRemaining': 0,
        }),
      );
    expectTheOrder(_right(await orders.fetch('o-1')));
    expect(_right(await orders.pay('o-1')).status, OrderStatus.paid);
    expect(orders.known('o-1')!.status, OrderStatus.paid);
    expect(_right(await orders.cancel('o-1')).status, OrderStatus.cancelled);
  });

  test('a status this version does not know is not a failure', () async {
    backend.on(
      'GET /api/orders/o-1',
      (_) => Reply(200, <String, Object?>{..._order, 'status': 'RETURNED'}),
    );
    expect(_right(await orders.fetch('o-1')).status, OrderStatus.unknown);
  });

  test('finds the newest unpaid order, if there is one', () async {
    List<Object?> content = <Object?>[_order];
    backend.on(
      'GET /api/orders',
      (_) => Reply(200, <String, Object?>{'content': content, 'total': 1}),
    );
    expectTheOrder(_right(await orders.newestUnpaid())!);
    expect(backend.requests.single.query, <String, String>{
      'status': 'PENDING',
      'page': '0',
      'size': '1',
    });

    content = <Object?>[];
    expect(_right(await orders.newestUnpaid()), isNull);
  });

  test('maps failures, and an answer without an id is one', () async {
    backend
      ..on('POST /api/orders/o-1/payment', (_) => apiError(409, 'expired'))
      ..on('GET /api/orders/o-1', (_) => apiError(404, 'no such order'))
      ..on(
        'POST /api/orders/o-1/cancel',
        (_) => const Reply(200, <String, Object?>{}),
      )
      ..on('GET /api/orders', (_) => offline());
    Failure failure(Either<Failure, Object?> result) =>
        result.getLeft().toNullable()!;
    expect(failure(await orders.pay('o-1')), isA<ConflictFailure>());
    expect(failure(await orders.fetch('o-1')), isA<NotFoundFailure>());
    expect(failure(await orders.cancel('o-1')), isA<ServerFailure>());
    expect(failure(await orders.newestUnpaid()), isA<NetworkFailure>());
  });
}
