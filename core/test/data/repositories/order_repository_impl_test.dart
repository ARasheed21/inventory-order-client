import 'package:core/core.dart';
import 'package:core/data/repositories/order_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:test/test.dart';

import '../../support/fake_backend.dart';
import '../../support/saved.dart';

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
    'recipientName': 'Mona Ali',
    'phone': '01001234567',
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
  late SavedDatabase phone;

  /// As after a start of the app: only what is on the phone is left.
  void start() => orders = OrderRepositoryImpl(
    dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
      ..httpClientAdapter = backend,
    cache: InMemoryReadCache(),
    saved: SavedData(phone, owner: () => 'alice'),
  );

  setUp(() {
    backend = FakeBackend();
    phone = SavedDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await pumpEventQueue();
      await phone.close();
    });
    start();
  });

  void expectTheOrder(Order order) {
    expect(order.id, 'o-1');
    expect(order.status, OrderStatus.pending);
    expect(order.total!.amount, '108.90');
    expect(order.secondsToPay, 893);
    expect(order.placedAt, DateTime.utc(2026, 12, 25, 18));
    expect(order.address!.recipientName, 'Mona Ali');
    expect(order.address!.phone, '01001234567');
    expect(order.address!.street, 'Tahrir Street 1');
    expect(order.address!.state, isNull);
    final OrderLine line = order.lines.single;
    expect(line.productId, 'p-1');
    expect(line.name, 'Desk Lamp');
    expect(line.quantity, 2);
    expect(line.total!.amount, '90.00');
  }

  test('orders are there after a restart, in their last state', () async {
    backend
      ..on(
        'GET /api/orders',
        (_) => const Reply(200, <String, Object?>{
          'content': <Object?>[_order],
          'page': 0,
          'size': 20,
          'total': 1,
        }),
      )
      ..on(
        'POST /api/orders/o-1/payment',
        (_) => Reply(200, <String, Object?>{..._order, 'status': 'PAID'}),
      );
    await orders.list();
    await pumpEventQueue();
    start();
    expectTheOrder((await orders.saved()).single);
    expect(orders.known('o-1')?.status, OrderStatus.pending);

    await orders.pay('o-1');
    await pumpEventQueue();
    start();
    expect((await orders.saved()).single.status, OrderStatus.paid);
  });

  test('an order that the server does not have is forgotten', () async {
    await phone.saveOrders('alice', <Order>[orderPlaced(DateTime.utc(2026))]);
    await orders.saved();
    expect(orders.known('o-1'), isNotNull);

    backend.on('GET /api/orders/o-1', (_) => apiError(404, 'gone'));
    await orders.fetch('o-1');

    expect(orders.known('o-1'), isNull);
    expect(await orders.saved(), isEmpty);
  });

  test('reads the orders page by page and remembers them', () async {
    int total = 21;
    backend.on(
      'GET /api/orders',
      (_) => Reply(200, <String, Object?>{
        'content': <Object?>[
          _order,
          // It could not be opened.
          <String, Object?>{..._order, 'id': ''},
        ],
        'page': 0,
        'size': 20,
        'total': total,
      }),
    );

    final OrderPage first = _right(await orders.list());
    expectTheOrder(first.orders.single);
    expect(first.hasMore, isTrue);
    expectTheOrder(orders.known('o-1')!);
    expect(_right(await orders.list(page: 1)).hasMore, isFalse);
    total = 20;
    expect(_right(await orders.list()).hasMore, isFalse);
    expect(
      <Map<String, String>>[
        for (final SeenRequest r in backend.requests.take(2)) r.query,
      ],
      <Map<String, String>>[
        <String, String>{'page': '0', 'size': '20'},
        <String, String>{'page': '1', 'size': '20'},
      ],
    );
  });

  test('an empty page is the last one, whatever the total says', () async {
    backend.on(
      'GET /api/orders',
      (_) => const Reply(200, <String, Object?>{
        'content': <Object?>[],
        'page': 0,
        'size': 20,
        'total': 99,
      }),
    );
    final OrderPage page = _right(await orders.list());
    expect(page.orders, isEmpty);
    expect(page.hasMore, isFalse);
  });

  test('reads the timeline of an order', () async {
    backend.on(
      'GET /api/orders/o-1/timeline',
      (_) => const Reply(200, <Object?>[
        <String, Object?>{'status': 'PENDING', 'at': '2026-12-25T18:00:00Z'},
        <String, Object?>{'status': 'PAID', 'at': '2026-12-25T18:05:00.123Z'},
      ]),
    );
    final List<OrderStep> steps = _right(await orders.timeline('o-1'));
    expect(steps.map((OrderStep s) => s.status), <OrderStatus>[
      OrderStatus.pending,
      OrderStatus.paid,
    ]);
    expect(steps.first.at, DateTime.utc(2026, 12, 25, 18));
  });

  test('orders the cart, delivered to an address', () async {
    backend.on('POST /api/cart/checkout', (_) => const Reply(201, _order));
    final Address address = Address.validate(
      recipientName: 'Mona Ali',
      phone: '0100 123 4567',
      street: 'Tahrir Street 1',
      city: 'Cairo',
      postalCode: '11511',
      country: 'EG',
    ).getOrElse((_) => fail('valid'));

    expect(orders.known('o-1'), isNull);
    expectTheOrder(_right(await orders.checkOut(address)));
    expect(backend.requests.single.body, <String, Object?>{
      'shippingAddress': <String, Object?>{
        'recipientName': 'Mona Ali',
        'phone': '01001234567',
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

  test('starts a payment, for real or simulated', () async {
    String provider = 'PAYMOB';
    backend.on(
      'POST /api/orders/o-1/payment-session',
      (_) => Reply(200, <String, Object?>{
        'provider': provider,
        'publicKey': 'public',
        'clientSecret': 'secret',
      }),
    );
    expect(
      _right(await orders.startPayment('o-1')),
      isA<SheetPayment>()
          .having((SheetPayment p) => p.publicKey, 'publicKey', 'public')
          .having((SheetPayment p) => p.clientSecret, 'clientSecret', 'secret')
          .having((SheetPayment p) => '$p', 'text', isNot(contains('secret'))),
    );
    provider = 'SIMULATED';
    expect(_right(await orders.startPayment('o-1')), isA<SimulatedPayment>());

    provider = 'ANOTHER';
    expect((await orders.startPayment('o-1')).isLeft(), isTrue);
    backend.on(
      'POST /api/orders/o-1/payment-session',
      (_) => apiError(409, 'Only orders in EGP can be paid'),
    );
    expect(
      (await orders.startPayment('o-1')).getLeft().toNullable(),
      isA<ConflictFailure>(),
    );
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
      (_) => Reply(200, <String, Object?>{
        'content': content,
        'page': 0,
        'size': 1,
        'total': 1,
      }),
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
      ..on('GET /api/orders', (_) => offline())
      ..on('GET /api/orders/o-1/timeline', (_) => apiError(404, 'none'));
    Failure failure(Either<Failure, Object?> result) =>
        result.getLeft().toNullable()!;
    expect(failure(await orders.pay('o-1')), isA<ConflictFailure>());
    expect(failure(await orders.fetch('o-1')), isA<NotFoundFailure>());
    expect(failure(await orders.cancel('o-1')), isA<ServerFailure>());
    expect(failure(await orders.newestUnpaid()), isA<NetworkFailure>());
    expect(failure(await orders.list()), isA<NetworkFailure>());
    expect(failure(await orders.timeline('o-1')), isA<NotFoundFailure>());
  });
}
