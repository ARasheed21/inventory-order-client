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

  /// Whether the server would find [product] with this filter.
  bool matches(Product product) {
    final String text = search.toLowerCase();
    return (product.name.toLowerCase().contains(text) ||
            product.description.toLowerCase().contains(text)) &&
        (category == null ||
            product.category?.toLowerCase() == category!.toLowerCase());
  }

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

  /// The products on the phone that match [filter], by name. They may be out
  /// of date. Empty when there are none, or they cannot be read.
  Future<List<Product>> saved(ProductFilter filter);

  /// The categories of the products on the phone, in alphabetical order.
  Future<List<String>> savedCategories();

  /// Loads one product; [NotFoundFailure] when it does not exist any more.
  Future<Either<Failure, Product>> fetch(String id);

  /// The product as last loaded during this login, without asking the server.
  /// Includes those that [saved] has found.
  Product? known(String id);

  /// Every category that has a product, in alphabetical order.
  Future<Either<Failure, List<String>>> categories();
}
