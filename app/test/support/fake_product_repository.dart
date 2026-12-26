import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

/// The [n]th photo in tests.
ProductImage photoOf(int n) => ProductImage(
  small: 'https://shop/$n/small',
  large: 'https://shop/$n/large',
);

/// A product with the photos [images].
Product productOf(
  int n, {
  int available = 5,
  String category = 'Lighting',
  List<int> images = const <int>[],
}) => Product(
  id: 'p-$n',
  name: 'Product $n',
  description: 'About product $n',
  price: '$n.00',
  currency: 'USD',
  category: category,
  available: available,
  images: images.map(photoOf).toList(),
);

/// A shop in memory that filters and pages like the server.
final class FakeProductRepository implements ProductRepository {
  List<Product> products = <Product>[productOf(1), productOf(2)];

  /// While set, every answer is this failure.
  Failure? failure;

  /// How many times each kind of request was made.
  final List<(ProductFilter, int)> listed = <(ProductFilter, int)>[];

  final Map<String, Product> _known = <String, Product>{};

  Either<Failure, T> _answer<T>(T Function() value) {
    final Failure? failure = this.failure;
    return failure == null ? Right(value()) : Left(failure);
  }

  @override
  Future<Either<Failure, ProductPage>> list(
    ProductFilter filter, {
    int page = 0,
  }) async {
    listed.add((filter, page));
    return _answer(() {
      final List<Product> matching = products
          .where(
            (Product p) =>
                p.name.toLowerCase().contains(filter.search.toLowerCase()) &&
                (filter.category == null || p.category == filter.category),
          )
          .toList();
      final int start = page * ProductRepository.pageSize;
      final List<Product> shown = matching
          .skip(start)
          .take(ProductRepository.pageSize)
          .toList();
      for (final Product p in shown) {
        _known[p.id] = p;
      }
      return ProductPage(
        products: shown,
        hasMore: start + shown.length < matching.length,
      );
    });
  }

  /// What is on the phone.
  List<Product> onPhone = <Product>[];

  @override
  Future<List<Product>> saved(ProductFilter filter) async =>
      onPhone.where(filter.matches).toList();

  @override
  Future<List<String>> savedCategories() async =>
      <String>{for (final Product p in onPhone) p.category!}.toList();

  @override
  Future<Either<Failure, Product>> fetch(String id) async {
    final Product? product = products
        .where((Product p) => p.id == id)
        .firstOrNull;
    if (failure == null && product == null) {
      return const Left(NotFoundFailure());
    }
    return _answer(() => product!);
  }

  @override
  Product? known(String id) => _known[id];

  @override
  Future<Either<Failure, List<String>>> categories() async => _answer(
    () => <String>{for (final Product p in products) p.category!}.toList(),
  );
}
