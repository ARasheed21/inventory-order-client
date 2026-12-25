import 'package:fpdart/fpdart.dart' hide Order;

import '../entities/address.dart';
import '../entities/order.dart';
import '../failures.dart';
import '../resource_key.dart';

/// Lightweight order read model summary used by the foundation's
/// hint→refetch demonstration screen.
final class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.total,
  });

  final String id;
  final String status;
  final double total;
}

/// Domain contract for the orders of the logged-in customer. An order that
/// does not exist, or belongs to someone else, is a [NotFoundFailure].
abstract interface class OrderRepository {
  /// Cache key under which the latest order list is stored.
  static final ResourceKey listKey = ResourceKey('orders', 'list');

  Future<Either<Failure, List<OrderSummary>>> listOrders();

  /// Orders everything in the server's cart and empties it, or changes
  /// nothing. An empty cart is a [ConflictFailure].
  Future<Either<Failure, Order>> checkOut(Address address);

  Future<Either<Failure, Order>> fetch(String id);

  /// The last order that waits for its payment, or `null`.
  Future<Either<Failure, Order?>> newestUnpaid();

  Future<Either<Failure, Order>> pay(String id);

  Future<Either<Failure, Order>> cancel(String id);

  /// The order as last seen since the login, without asking the server.
  Order? known(String id);
}
