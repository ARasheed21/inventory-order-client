import 'package:core/data/cache/read_cache.dart';
import 'package:core/data/repositories/order_repository_impl.dart';
import 'package:core/domain/repositories/order_repository.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

import '../../support/fake_backend.dart';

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
}
