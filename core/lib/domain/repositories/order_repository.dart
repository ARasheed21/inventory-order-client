import 'package:fpdart/fpdart.dart' hide Order;
import 'package:meta/meta.dart';

import '../entities/address.dart';
import '../entities/order.dart';
import '../entities/payment_session.dart';
import '../failures.dart';

/// One page of the customer's orders.
@immutable
final class OrderPage {
  const OrderPage({required this.orders, required this.hasMore});

  final List<Order> orders;
  final bool hasMore;
}

/// Domain contract for the orders of the logged-in customer. An order that
/// does not exist, or belongs to someone else, is a [NotFoundFailure].
abstract interface class OrderRepository {
  static const int pageSize = 20;

  /// Loads one [page] of the orders, newest first, starting at 0.
  Future<Either<Failure, OrderPage>> list({int page = 0});

  /// The orders on the phone, newest first. They may be out of date, and their
  /// time to pay is. Empty when there are none, or they cannot be read.
  Future<List<Order>> saved();

  /// What happened to an order so far, oldest first.
  Future<Either<Failure, List<OrderStep>>> timeline(String id);

  /// Orders everything in the server's cart and empties it, or changes
  /// nothing. An empty cart is a [ConflictFailure].
  Future<Either<Failure, Order>> checkOut(Address address);

  Future<Either<Failure, Order>> fetch(String id);

  /// The last order that waits for its payment, or `null`.
  Future<Either<Failure, Order?>> newestUnpaid();

  /// Starts a payment over the amount of the order. Nothing is paid by this,
  /// also when it fails.
  Future<Either<Failure, PaymentSession>> startPayment(String id);

  /// Pays without money, after a [SimulatedPayment]. A server that takes real
  /// payments refuses it.
  Future<Either<Failure, Order>> pay(String id);

  Future<Either<Failure, Order>> cancel(String id);

  /// The order as last seen since the login, without asking the server.
  /// Includes those that [saved] has found.
  Order? known(String id);
}
