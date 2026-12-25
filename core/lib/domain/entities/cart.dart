import 'package:meta/meta.dart';

import 'money.dart';
import 'product.dart';

/// One entry of the server's cart: only which product, and how many.
@immutable
final class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
  });

  final String id;
  final String productId;
  final int quantity;

  CartItem withQuantity(int quantity) =>
      CartItem(id: id, productId: productId, quantity: quantity);

  @override
  String toString() => 'CartItem($id, $quantity x $productId)';
}

/// A [CartItem] together with its product.
@immutable
final class CartLine {
  const CartLine({required this.item, required this.product});

  final CartItem item;

  /// `null` when the product does not exist any more.
  final Product? product;

  String get id => item.id;

  int get quantity => item.quantity;

  /// Units that can be ordered.
  int get available => product?.available ?? 0;

  /// Whether fewer units are left than this line holds.
  bool get isShort => quantity > available;

  /// The next smaller quantity, or `null` when there is none. Above
  /// [available] it goes straight to what is left.
  int? get lower {
    if (available <= 0 || quantity <= 1) return null;
    return isShort ? available : quantity - 1;
  }

  /// The next larger quantity, or `null` when there are no more units.
  int? get higher => quantity < available ? quantity + 1 : null;

  /// `null` when the price is not known.
  Money? get total {
    final Product? product = this.product;
    return product == null
        ? null
        : Money.tryParse(product.price, product.currency)?.times(quantity);
  }

  CartLine withQuantity(int quantity) =>
      CartLine(item: item.withQuantity(quantity), product: product);
}

/// Why a cart cannot be ordered as it is.
enum CheckoutObstacle {
  empty,

  /// A product is gone, sold out or short, or its price is not known.
  unavailable,

  /// An order has one currency.
  currencies,
}

/// What the customer is about to buy.
@immutable
final class Cart {
  Cart({required List<CartLine> lines, this.outdated = false})
    : lines = List<CartLine>.unmodifiable(lines);

  final List<CartLine> lines;

  /// Whether loading the current state failed, so that prices, availability
  /// and quantities may have changed.
  final bool outdated;

  /// One total for each currency, in the order of the lines.
  List<Money> get totals {
    final Map<String, Money> sums = <String, Money>{};
    for (final CartLine line in lines) {
      final Money? total = line.total;
      if (total == null) continue;
      sums.update(
        total.currency,
        (Money sum) => sum + total,
        ifAbsent: () => total,
      );
    }
    return sums.values.toList();
  }

  /// Whether every line has a price and is part of [totals].
  bool get isTotalComplete =>
      lines.every((CartLine line) => line.total != null);

  /// `null` when everything can be ordered.
  CheckoutObstacle? get obstacle {
    if (lines.isEmpty) return CheckoutObstacle.empty;
    if (!isTotalComplete || lines.any((CartLine line) => line.isShort)) {
      return CheckoutObstacle.unavailable;
    }
    return totals.length > 1 ? CheckoutObstacle.currencies : null;
  }

  /// Units by product id.
  Map<String, int> get units => <String, int>{
    for (final CartLine line in lines)
      line.item.productId: quantityOf(line.item.productId),
  };

  /// How many units of a product are in the cart.
  int quantityOf(String productId) => lines
      .where((CartLine line) => line.item.productId == productId)
      .fold(0, (int sum, CartLine line) => sum + line.quantity);
}
