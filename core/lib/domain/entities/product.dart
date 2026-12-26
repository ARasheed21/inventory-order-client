import 'package:meta/meta.dart';

/// A photo of a product in two sizes, both at a complete address. The file
/// behind an address never changes.
@immutable
final class ProductImage {
  const ProductImage({required this.small, required this.large});

  /// For lists: at most 480 pixels on the longer side.
  final String small;

  /// For the product page: at most 1,200 pixels on the longer side.
  final String large;

  @override
  bool operator ==(Object other) =>
      other is ProductImage && other.small == small && other.large == large;

  @override
  int get hashCode => Object.hash(small, large);

  @override
  String toString() => 'ProductImage($large)';
}

/// A product as a customer sees it in the shop.
@immutable
final class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.available,
    this.images = const <ProductImage>[],
  });

  final String id;
  final String name;
  final String description;

  /// The decimal amount as the server sends it, such as `45.00`.
  final String price;
  final String currency;
  final String? category;

  /// Units that can still be ordered, without those reserved by others.
  final int available;

  /// In display order. The first one is the cover.
  final List<ProductImage> images;

  bool get isOutOfStock => available <= 0;

  @override
  bool operator ==(Object other) =>
      other is Product &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.price == price &&
      other.currency == currency &&
      other.category == category &&
      other.available == available &&
      _sameImages(other.images);

  bool _sameImages(List<ProductImage> others) {
    if (others.length != images.length) return false;
    for (int i = 0; i < images.length; i++) {
      if (others[i] != images[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    price,
    currency,
    category,
    available,
    Object.hashAll(images),
  );

  @override
  String toString() => 'Product($id, $name)';
}
