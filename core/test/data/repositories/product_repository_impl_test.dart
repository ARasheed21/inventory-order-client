import 'package:core/data/cache/read_cache.dart';
import 'package:core/data/cache/saved_data.dart';
import 'package:core/data/repositories/product_repository_impl.dart';
import 'package:core/domain/entities/product.dart';
import 'package:core/domain/failures.dart';
import 'package:core/domain/repositories/product_repository.dart';
import 'package:core/infrastructure/database/saved_database.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

import '../../support/fake_backend.dart';
import '../../support/saved.dart';

const Map<String, Object?> _lamp = <String, Object?>{
  'id': 'p-1',
  'name': 'Lamp',
  'description': 'Desk lamp',
  'price': '45.00',
  'currency': 'USD',
  'category': 'Lighting',
  'quantityInStock': 25,
  'quantityAvailable': 22,
};

Reply _page(List<Object?> content, {int total = 1, int page = 0}) =>
    Reply(200, <String, Object?>{
      'content': content,
      'total': total,
      'page': page,
      'size': ProductRepository.pageSize,
    });

T _right<T>(Either<Failure, T> result) =>
    result.getOrElse((Failure f) => fail('expected an answer, got $f'));

void main() {
  late FakeBackend backend;
  late ReadCache cache;
  late ProductRepositoryImpl products;
  late SavedDatabase phone;

  /// As after a start of the app: only what is on the phone is left.
  void start({String slash = ''}) {
    cache = InMemoryReadCache();
    products = ProductRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'http://test/api$slash'))
        ..httpClientAdapter = backend,
      cache: cache,
      saved: SavedData(phone, owner: () => 'alice'),
    );
  }

  setUp(() {
    backend = FakeBackend();
    phone = SavedDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await pumpEventQueue();
      await phone.close();
    });
    start();
  });

  test('reads a product, with the units that can still be ordered', () async {
    backend.on('GET /api/products', (_) => _page(<Object?>[_lamp]));

    final Product lamp = _right(
      await products.list(const ProductFilter()),
    ).products.single;

    expect(lamp.id, 'p-1');
    expect(lamp.name, 'Lamp');
    expect(lamp.description, 'Desk lamp');
    expect(lamp.price, '45.00');
    expect(lamp.currency, 'USD');
    expect(lamp.category, 'Lighting');
    expect(lamp.available, 22);
    expect(lamp.isOutOfStock, isFalse);
  });

  group('photos', () {
    Future<List<ProductImage>> read(Object? images, {String base = ''}) async {
      backend.on(
        'GET /api/products/p-1',
        (_) => Reply(200, <String, Object?>{..._lamp, 'images': ?images}),
      );
      start(slash: base);
      return _right(await products.fetch('p-1')).images;
    }

    Map<String, String?> urls(String? small, String? large) =>
        <String, String?>{'id': 'a', 'smallUrl': small, 'largeUrl': large};

    test('get complete addresses, in the order of the server', () async {
      final List<ProductImage> images = await read(<Object?>[
        urls('/images/b/small', '/images/b/large'),
        urls('https://cdn.test/a-s.jpg', 'https://cdn.test/a-l.jpg?v=1'),
      ]);
      expect(images, const <ProductImage>[
        ProductImage(
          small: 'http://test/api/images/b/small',
          large: 'http://test/api/images/b/large',
        ),
        ProductImage(
          small: 'https://cdn.test/a-s.jpg',
          large: 'https://cdn.test/a-l.jpg?v=1',
        ),
      ]);
    });

    test('also when the API address ends with a slash', () async {
      final List<ProductImage> images = await read(<Object?>[
        urls('/images/b/small', '/images/b/large'),
      ], base: '/');
      expect(images.single.small, 'http://test/api/images/b/small');
    });

    test('with another kind of address are left out', () async {
      expect(
        await read(<Object?>[
          urls('http://cdn.test/s.jpg', 'http://cdn.test/l.jpg'),
          urls('images/b/small', 'images/b/large'),
          urls('//cdn.test/s.jpg', '//cdn.test/l.jpg'),
          urls('/images/b/small', null),
          urls('', ''),
          urls('https://', 'https://'),
        ]),
        isEmpty,
      );
    });

    test('are missing when an older server sends none', () async {
      expect(await read(null), isEmpty);
    });

    test('are there after a restart', () async {
      final List<ProductImage> images = await read(<Object?>[
        urls('/images/b/small', '/images/b/large'),
      ]);
      await pumpEventQueue();
      start();
      final List<Product> saved = await products.saved(const ProductFilter());
      expect(saved.single.images, images);
    });
  });

  test('a product that is completely reserved is out of stock', () async {
    backend.on(
      'GET /api/products/p-1',
      (_) => Reply(200, <String, Object?>{..._lamp, 'quantityAvailable': 0}),
    );
    expect(_right(await products.fetch('p-1')).isOutOfStock, isTrue);
  });

  test('sends the search, the category and the page', () async {
    backend.on('GET /api/products', (_) => _page(const <Object?>[]));

    await products.list(
      const ProductFilter(search: 'desk & lamp', category: 'Home office'),
      page: 2,
    );

    expect(backend.requests.single.query, <String, String>{
      'search': 'desk & lamp',
      'category': 'Home office',
      'page': '2',
      'size': '20',
    });
  });

  test('sends no search and category when there is no filter', () async {
    backend.on('GET /api/products', (_) => _page(const <Object?>[]));
    await products.list(const ProductFilter());
    expect(backend.requests.single.query.keys, <String>['page', 'size']);
  });

  test('knows when the last page is reached', () async {
    Future<bool> hasMore(int total, int page, {bool empty = false}) async {
      backend.on(
        'GET /api/products',
        (_) => _page(<Object?>[if (!empty) _lamp], total: total, page: page),
      );
      return _right(
        await products.list(const ProductFilter(), page: page),
      ).hasMore;
    }

    expect(await hasMore(21, 0), isTrue);
    expect(await hasMore(20, 0), isFalse);
    expect(await hasMore(41, 1), isTrue);
    expect(await hasMore(40, 1), isFalse);
    // Products were removed since: an empty page never leads to another one.
    expect(await hasMore(100, 1, empty: true), isFalse);
  });

  test('remembers listed products until the login ends', () async {
    backend.on('GET /api/products', (_) => _page(<Object?>[_lamp]));
    expect(products.known('p-1'), isNull);

    await products.list(const ProductFilter());
    expect(products.known('p-1')?.name, 'Lamp');

    cache.clear();
    expect(products.known('p-1'), isNull);
  });

  test('forgets a product that is gone', () async {
    backend.on('GET /api/products', (_) => _page(<Object?>[_lamp]));
    backend.on(
      'GET /api/products/p-1',
      (_) => apiError(404, 'Product not found: p-1'),
    );
    await products.list(const ProductFilter());

    final Either<Failure, Product> result = await products.fetch('p-1');

    expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
    expect(products.known('p-1'), isNull);
  });

  group('after a restart', () {
    test('every product that was loaded is there', () async {
      backend
        ..on('GET /api/products', (_) => _page(<Object?>[_lamp]))
        ..on(
          'GET /api/products/p-2',
          (_) => Reply(200, <String, Object?>{..._lamp, 'id': 'p-2'}),
        );
      await products.list(const ProductFilter());
      await products.fetch('p-2');
      await pumpEventQueue();
      start();

      expect(products.known('p-1'), isNull);
      expect(
        (await products.saved(
          const ProductFilter(),
        )).map((Product p) => (p.id, p.available)),
        <(String, int)>[('p-1', 22), ('p-2', 22)],
      );
      expect(products.known('p-1')?.name, 'Lamp');
    });

    test('they can be searched and filtered like on the server', () async {
      await phone.saveProducts('alice', <Product>[
        lamp(),
        lamp(id: 'p-2', name: 'Chair', category: null),
        lamp(id: 'p-3', name: 'Floor LAMP', category: 'lighting'),
      ]);
      Future<List<String>> found(ProductFilter filter) async => <String>[
        for (final Product p in await products.saved(filter)) p.id,
      ];

      expect(await found(const ProductFilter(search: 'lamp')), <String>[
        'p-1',
        'p-3',
      ]);
      expect(
        await found(const ProductFilter(search: '100% WOOL_')),
        <String>['p-2', 'p-1', 'p-3'],
        reason: 'the description counts too',
      );
      expect(await found(const ProductFilter(category: 'Lighting')), <String>[
        'p-1',
        'p-3',
      ]);
      expect(
        await found(const ProductFilter(search: 'chair', category: 'Lighting')),
        isEmpty,
      );
      expect(await products.savedCategories(), <String>['Lighting']);
    });

    test('one that is gone from the shop is gone from the phone', () async {
      await phone.saveProducts('alice', <Product>[lamp()]);
      backend.on('GET /api/products/p-1', (_) => apiError(404, 'gone'));
      await products.fetch('p-1');

      expect(await products.saved(const ProductFilter()), isEmpty);
    });
  });

  test('a saved product does not replace a newer one', () async {
    backend.on('GET /api/products/p-1', (_) => const Reply(200, _lamp));
    await products.fetch('p-1');
    await phone.saveProducts('alice', <Product>[lamp(available: 1)]);

    final List<Product> saved = await products.saved(const ProductFilter());
    expect(saved.single.available, 22);
    expect(products.known('p-1')?.available, 22);
  });

  test('lists the categories', () async {
    backend.on(
      'GET /api/products/categories',
      (_) => const Reply(200, <String>['Audio', 'Lighting']),
    );
    expect(_right(await products.categories()), <String>['Audio', 'Lighting']);
  });

  test('a lost connection is a failure, not an exception', () async {
    for (final String path in <String>['', '/p-1', '/categories']) {
      backend.on('GET /api/products$path', (_) => offline());
    }
    expect(<Failure?>[
      (await products.list(const ProductFilter())).getLeft().toNullable(),
      (await products.fetch('p-1')).getLeft().toNullable(),
      (await products.categories()).getLeft().toNullable(),
    ], everyElement(isA<NetworkFailure>()));
  });
}
