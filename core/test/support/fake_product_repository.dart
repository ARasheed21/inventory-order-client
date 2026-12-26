import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';

Product productOf(int n, {int available = 5}) => Product(
  id: 'p-$n',
  name: 'Product $n',
  description: 'About $n',
  price: '$n.00',
  currency: 'USD',
  category: 'Lighting',
  available: available,
);

/// A page with products numbered from [first] to [last].
Either<Failure, ProductPage> pageOf(
  int first,
  int last, {
  bool hasMore = false,
}) => Right(
  ProductPage(
    products: <Product>[for (int n = first; n <= last; n++) productOf(n)],
    hasMore: hasMore,
  ),
);

/// One request for a page; the test decides when it is answered.
final class PageRequest {
  PageRequest(this.filter, this.page);

  final ProductFilter filter;
  final int page;
  final Completer<Either<Failure, ProductPage>> _answer =
      Completer<Either<Failure, ProductPage>>();

  Future<void> answer(Either<Failure, ProductPage> result) async {
    _answer.complete(result);
    await Future<void>.delayed(Duration.zero);
  }
}

final class FakeProductRepository implements ProductRepository {
  final List<PageRequest> requests = <PageRequest>[];
  final Map<String, Product> remembered = <String, Product>{};
  Future<Either<Failure, Product>> Function(String id) onFetch = (_) async =>
      const Left(NetworkFailure());
  Future<Either<Failure, List<String>>> Function() onCategories = () async =>
      const Left(NetworkFailure());

  @override
  Future<Either<Failure, ProductPage>> list(
    ProductFilter filter, {
    int page = 0,
  }) {
    final PageRequest request = PageRequest(filter, page);
    requests.add(request);
    return request._answer.future;
  }

  /// While set, reading from the phone takes that long.
  Future<void>? beforeSaved;

  /// What is on the phone.
  List<Product> onPhone = <Product>[];

  @override
  Future<List<Product>> saved(ProductFilter filter) async {
    final List<Product> found = onPhone.where(filter.matches).toList();
    await beforeSaved;
    return found;
  }

  @override
  Future<List<String>> savedCategories() async =>
      <String>{for (final Product p in onPhone) p.category!}.toList();

  @override
  Future<Either<Failure, Product>> fetch(String id) => onFetch(id);

  @override
  Product? known(String id) => remembered[id];

  @override
  Future<Either<Failure, List<String>>> categories() => onCategories();
}
