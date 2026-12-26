import 'package:core/core.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:test/test.dart';

import '../../support/saved.dart';

void main() {
  late SavedDatabase store;

  setUp(() => store = SavedDatabase(NativeDatabase.memory()));
  tearDown(() => store.close());

  group('products', () {
    test('come back as they were, by name', () async {
      final Product shade = lamp(id: 'p-2', name: 'a Shade', category: null);
      await store.saveProducts('alice', <Product>[lamp(), shade]);

      expect(await store.products('alice'), <Product>[shade, lamp()]);
    });

    test('are replaced by their newer state', () async {
      await store.saveProducts('alice', <Product>[lamp()]);
      await store.saveProducts('alice', <Product>[lamp(available: 0)]);

      expect(await store.products('alice'), <Product>[lamp(available: 0)]);
    });

    test('can be forgotten one by one', () async {
      await store.saveProducts('alice', <Product>[lamp(), lamp(id: 'p-2')]);
      await store.saveProducts('bob', <Product>[lamp()]);
      await store.forgetProduct('alice', 'p-1');

      expect(await store.products('alice'), <Product>[lamp(id: 'p-2')]);
      expect(await store.products('bob'), <Product>[lamp()]);
    });
  });

  group('orders', () {
    test('come back with every detail', () async {
      final DateTime at = DateTime.utc(2026, 12, 26, 10, 30, 0, 123, 456);
      await store.saveOrders('alice', <Order>[orderPlaced(at)]);

      final Order order = (await store.orders('alice')).single;
      expect(order.id, 'o-1');
      expect(order.status, OrderStatus.paid);
      expect(order.placedAt, at);
      expect(order.secondsToPay, 0);
      expect('${order.total}', 'Money(USD 90.00)');
      expect(order.lines.single.productId, 'p-1');
      expect(order.lines.single.name, 'Desk Lamp');
      expect(order.lines.single.quantity, 2);
      expect('${order.lines.single.unitPrice}', 'Money(USD 45.00)');
      expect(order.address?.street, 'Tahrir 1');
      expect(order.address?.city, 'Cairo');
      expect(order.address?.state, isNull);
      expect(order.address?.postalCode, '11511');
      expect(order.address?.country, 'EG');
    });

    test('may lack what the server did not say', () async {
      await store.saveOrders('alice', <Order>[
        Order(
          id: 'o-1',
          status: OrderStatus.unknown,
          lines: const <OrderLine>[
            OrderLine(productId: '', name: '', quantity: 0, unitPrice: null),
          ],
          total: null,
          address: null,
          secondsToPay: 0,
        ),
      ]);

      final Order order = (await store.orders('alice')).single;
      expect(order.status, OrderStatus.unknown);
      expect(order.lines.single.unitPrice, isNull);
      expect(order.total, isNull);
      expect(order.address, isNull);
      expect(order.placedAt, isNull);
    });

    test('are sorted from new to old, like on the server', () async {
      final DateTime at = DateTime.utc(2026, 12, 26, 10);
      await store.saveOrders('alice', <Order>[
        orderPlaced(null, id: 'without'),
        orderPlaced(at, id: 'old'),
        // Within the same second.
        orderPlaced(at.add(const Duration(milliseconds: 5)), id: 'new'),
      ]);

      expect((await store.orders('alice')).map((Order o) => o.id), <String>[
        'new',
        'old',
        'without',
      ]);
    });

    test('are replaced, forgotten and kept apart by owner', () async {
      final DateTime at = DateTime.utc(2026);
      await store.saveOrders('alice', <Order>[
        orderPlaced(at, status: OrderStatus.pending, secondsToPay: 60),
        orderPlaced(at, id: 'o-2'),
      ]);
      await store.saveOrders('alice', <Order>[orderPlaced(at)]);
      await store.forgetOrder('alice', 'o-2');

      final List<Order> orders = await store.orders('alice');
      expect(orders.single.status, OrderStatus.paid);
      expect(await store.orders('bob'), isEmpty);
    });

    test('that another version of the app wrote are left out', () async {
      await store.saveOrders('alice', <Order>[orderPlaced(DateTime.utc(2026))]);
      await store
          .into(store.savedOrders)
          .insert(
            SavedOrdersCompanion.insert(
              owner: 'alice',
              id: 'o-2',
              body: '{"odd": true}',
              placedAt: const Value<int?>(1),
            ),
          );

      expect((await store.orders('alice')).single.id, 'o-1');
    });
  });

  test('clear deletes the data of every owner', () async {
    await store.saveProducts('alice', <Product>[lamp()]);
    await store.saveOrders('bob', <Order>[orderPlaced(DateTime.utc(2026))]);
    await store.clear();

    expect(await store.products('alice'), isEmpty);
    expect(await store.orders('bob'), isEmpty);
  });
}
