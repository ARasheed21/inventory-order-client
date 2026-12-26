import 'package:meta/meta.dart';

import 'address.dart';
import 'money.dart';

/// Where an order stands.
enum OrderStatus {
  pending,
  paid,
  shipped,
  delivered,
  cancelled,

  /// Added to the server after this version of the app.
  unknown;

  /// Whether the money has arrived.
  bool get isPaid => this == paid || this == shipped || this == delivered;

  /// Reads the contract's name, such as `PENDING`.
  static OrderStatus fromWire(String? name) => values.firstWhere(
    (OrderStatus status) => status.name.toUpperCase() == name,
    orElse: () => unknown,
  );
}

/// One product of an order, as it was when the order was placed.
@immutable
final class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String name;
  final int quantity;

  /// `null` when the server's price cannot be read.
  final Money? unitPrice;

  Money? get total => unitPrice?.times(quantity);
}

@immutable
final class Order {
  Order({
    required this.id,
    required this.status,
    required List<OrderLine> lines,
    required this.total,
    required this.address,
    required this.secondsToPay,
    this.placedAt,
  }) : lines = List<OrderLine>.unmodifiable(lines);

  /// Also the order number that customers see.
  final String id;
  final OrderStatus status;
  final List<OrderLine> lines;

  /// `null` when the server's amount cannot be read.
  final Money? total;
  final Address? address;

  /// How long the units were still reserved when the server answered, as the
  /// server counts. 0 when the time is over or the order is not pending.
  final int secondsToPay;

  /// `null` when the server did not say.
  final DateTime? placedAt;

  /// Whether nothing can happen to it any more.
  bool get isFinished =>
      status == OrderStatus.delivered || status == OrderStatus.cancelled;

  /// Whether it still waits for its payment although the time is over. The
  /// server cancels such an order shortly.
  bool get isTooLateToPay => status == OrderStatus.pending && secondsToPay <= 0;

  /// The same order when its time to pay is over.
  Order outOfTime() => Order(
    id: id,
    status: status,
    lines: lines,
    total: total,
    address: address,
    secondsToPay: 0,
    placedAt: placedAt,
  );

  /// Units by product id.
  Map<String, int> get units {
    final Map<String, int> units = <String, int>{};
    for (final OrderLine line in lines) {
      units.update(
        line.productId,
        (int sum) => sum + line.quantity,
        ifAbsent: () => line.quantity,
      );
    }
    return units;
  }
}

/// Something that happened to an order.
@immutable
final class OrderStep {
  const OrderStep({required this.status, required this.at});

  /// What the order became.
  final OrderStatus status;
  final DateTime at;
}
