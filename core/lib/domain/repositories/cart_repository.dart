import 'package:fpdart/fpdart.dart';

import '../entities/cart.dart';
import '../failures.dart';

/// Domain contract for the cart of the logged-in customer. Whatever does not
/// exist any more, an item or a product, is a [NotFoundFailure].
abstract interface class CartRepository {
  /// Everything in the cart, in no particular order.
  Future<Either<Failure, List<CartItem>>> items();

  /// Adds [quantity] units, on top of those already in the cart. Answers with
  /// the item and its new quantity.
  Future<Either<Failure, CartItem>> add(String productId, int quantity);

  /// Replaces the quantity of one item.
  Future<Either<Failure, CartItem>> setQuantity(String itemId, int quantity);

  Future<Either<Failure, void>> remove(String itemId);
}
