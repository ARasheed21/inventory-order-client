import 'package:meta/meta.dart';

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
      other.available == available;

  @override
  int get hashCode =>
      Object.hash(id, name, description, price, currency, category, available);

  @override
  String toString() => 'Product($id, $name)';
}
