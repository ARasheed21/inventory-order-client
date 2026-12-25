import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';

import '../entities/product.dart';
import '../failures.dart';

/// What the customer is looking for. Both parts apply together.
@immutable
final class ProductFilter {
  const ProductFilter({this.search = '', this.category});

  /// Looked up in names and descriptions; empty means everything.
  final String search;

  /// `null` means every category.
  final String? category;

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.search == search &&
      other.category == category;

  @override
  int get hashCode => Object.hash(search, category);

  @override
  String toString() => 'ProductFilter("$search", $category)';
}

/// One page of the product list.
@immutable
final class ProductPage {
  const ProductPage({required this.products, required this.hasMore});

  final List<Product> products;
  final bool hasMore;
}

/// Domain contract for browsing the shop.
abstract interface class ProductRepository {
  static const int pageSize = 20;

  /// Loads one [page] of the products that match [filter], starting at 0.
  Future<Either<Failure, ProductPage>> list(
    ProductFilter filter, {
    int page = 0,
  });

  /// Loads one product; [NotFoundFailure] when it does not exist any more.
  Future<Either<Failure, Product>> fetch(String id);

  /// The product as last loaded during this login, without asking the server.
  Product? known(String id);

  /// Every category that has a product, in alphabetical order.
  Future<Either<Failure, List<String>>> categories();
}
