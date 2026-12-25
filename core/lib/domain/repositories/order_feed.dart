import 'package:meta/meta.dart';

/// Live messages about orders. They are hints only: whoever receives one asks
/// the order repository for the current state (FR-007).
abstract interface class OrderFeed {
  /// What happens to the customer's orders, or only to [orderId], while
  /// someone listens. Without [orderId] only expired reservations and failed
  /// payments are reported.
  Stream<OrderSignal> watch({String? orderId});
}

@immutable
sealed class OrderSignal {
  const OrderSignal();
}

/// Messages arrive from now on. Those before it are lost, so this is the
/// moment to load the order.
final class OrderFeedConnected extends OrderSignal {
  const OrderFeedConnected();
}

/// Something happened to an order.
final class OrderHint extends OrderSignal {
  const OrderHint({required this.orderId, required this.event, this.reason});

  final String orderId;
  final OrderEvent event;

  /// The server's technical reason for a failed payment.
  final String? reason;
}

/// What the server reports (contracts/ws/asyncapi-ws.md).
enum OrderEvent {
  paid('PAID'),
  cancelled('CANCELLED'),
  shipped('SHIPPED'),
  delivered('DELIVERED'),
  reservationExpired('RESERVATION_EXPIRED'),
  paymentFailed('PAYMENT_FAILED'),
  userUpdate('USER_UPDATE'),
  testUpdate('TEST_UPDATE');

  const OrderEvent(this.wireName);

  final String wireName;
}
