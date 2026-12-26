import 'package:drift/drift.dart';

import '../../data/cache/saved_data.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import 'order_json.dart';
import 'product_images_json.dart';

part 'saved_database.g.dart';

@DataClassName('SavedProduct')
class SavedProducts extends Table {
  TextColumn get owner => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get price => text()();
  TextColumn get currency => text()();
  TextColumn get category => text().nullable()();
  IntColumn get available => integer()();

  /// See `product_images_json.dart`. Since version 2.
  TextColumn get images => text().withDefault(const Constant<String>('[]'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{owner, id};
}

@DataClassName('SavedOrder')
class SavedOrders extends Table {
  TextColumn get owner => text()();
  TextColumn get id => text()();

  /// Microseconds since 1970, to sort by. `null` when the server did not say.
  IntColumn get placedAt => integer().nullable()();

  /// The whole order, see `order_json.dart`. It is only ever read as one.
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{owner, id};
}

/// [SavedDataStore] in an SQLite database. The platform decides where the
/// file is and opens it.
@DriftDatabase(tables: <Type>[SavedProducts, SavedOrders])
final class SavedDatabase extends _$SavedDatabase implements SavedDataStore {
  SavedDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) await m.addColumn(savedProducts, savedProducts.images);
    },
  );

  @override
  Future<List<Product>> products(String owner) =>
      (select(savedProducts)
            ..where(($SavedProductsTable t) => t.owner.equals(owner))
            ..orderBy(<OrderingTerm Function($SavedProductsTable)>[
              ($SavedProductsTable t) => OrderingTerm.asc(t.name.lower()),
              ($SavedProductsTable t) => OrderingTerm.asc(t.id),
            ]))
          .map(
            (SavedProduct p) => Product(
              id: p.id,
              name: p.name,
              description: p.description,
              price: p.price,
              currency: p.currency,
              category: p.category,
              available: p.available,
              images: decodeImages(p.images),
            ),
          )
          .get();

  @override
  Future<void> saveProducts(String owner, List<Product> products) => batch(
    (Batch batch) =>
        batch.insertAllOnConflictUpdate(savedProducts, <SavedProduct>[
          for (final Product p in products)
            SavedProduct(
              owner: owner,
              id: p.id,
              name: p.name,
              description: p.description,
              price: p.price,
              currency: p.currency,
              category: p.category,
              available: p.available,
              images: encodeImages(p.images),
            ),
        ]),
  );

  @override
  Future<void> forgetProduct(String owner, String id) =>
      (delete(savedProducts)..where(
            ($SavedProductsTable t) => t.owner.equals(owner) & t.id.equals(id),
          ))
          .go();

  @override
  Future<List<Order>> orders(String owner) async =>
      (await (select(savedOrders)
                ..where(($SavedOrdersTable t) => t.owner.equals(owner))
                ..orderBy(<OrderingTerm Function($SavedOrdersTable)>[
                  // Without a time comes last.
                  ($SavedOrdersTable t) => OrderingTerm.desc(t.placedAt),
                  ($SavedOrdersTable t) => OrderingTerm.desc(t.id),
                ]))
              .get())
          .map((SavedOrder row) => decodeOrder(row.body))
          .nonNulls
          .toList();

  @override
  Future<void> saveOrders(String owner, List<Order> orders) => batch(
    (Batch batch) => batch.insertAllOnConflictUpdate(savedOrders, <SavedOrder>[
      for (final Order order in orders)
        SavedOrder(
          owner: owner,
          id: order.id,
          placedAt: order.placedAt?.microsecondsSinceEpoch,
          body: encodeOrder(order),
        ),
    ]),
  );

  @override
  Future<void> forgetOrder(String owner, String id) =>
      (delete(savedOrders)..where(
            ($SavedOrdersTable t) => t.owner.equals(owner) & t.id.equals(id),
          ))
          .go();

  @override
  Future<void> clear() => transaction(() async {
    await delete(savedProducts).go();
    await delete(savedOrders).go();
  });
}
