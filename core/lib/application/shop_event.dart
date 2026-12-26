import 'package:app_telemetry/app_telemetry.dart';

import '../domain/entities/order.dart';
import '../domain/entities/product.dart';

/// What the app counts, see specs/feature/009-telemetry/spec.md. No event holds
/// anything about the customer, nor the number of an order.
sealed class ShopEvent extends AnalyticsEvent {
  const ShopEvent(super.name, [super.parameters]);

  static int _sum(Map<String, int> units) =>
      units.values.fold(0, (int sum, int quantity) => sum + quantity);

  /// Without an amount that cannot be read.
  static Map<String, Object> _money(
    String name,
    String? amount,
    String? currency,
  ) => switch (num.tryParse(amount ?? '')) {
    final num value when value.isFinite && currency != null => <String, Object>{
      name: value.toDouble(),
      'currency': currency,
    },
    _ => const <String, Object>{},
  };
}

final class SignedUp extends ShopEvent {
  const SignedUp() : super('sign_up');
}

final class LoggedIn extends ShopEvent {
  const LoggedIn() : super('login');
}

final class ProductViewed extends ShopEvent {
  ProductViewed(Product product)
    : super('view_item', <String, Object>{'item_id': product.id});
}

final class AddedToCart extends ShopEvent {
  AddedToCart(Product product, int quantity)
    : super('add_to_cart', <String, Object>{
        'item_id': product.id,
        'quantity': quantity,
        ...ShopEvent._money('price', product.price, product.currency),
      });
}

final class CheckoutBegun extends ShopEvent {
  /// [units] by product id.
  CheckoutBegun(Map<String, int> units)
    : super('begin_checkout', <String, Object>{'units': ShopEvent._sum(units)});
}

final class OrderPlaced extends ShopEvent {
  OrderPlaced(Order order)
    : super('order_placed', <String, Object>{
        'units': ShopEvent._sum(order.units),
      });
}

final class Purchased extends ShopEvent {
  Purchased(Order order)
    : super(
        'purchase',
        ShopEvent._money('value', order.total?.amount, order.total?.currency),
      );
}

enum PaymentFailureReason { refused, unknown }

final class PaymentFailed extends ShopEvent {
  const PaymentFailed(PaymentFailureReason reason)
    : super(
        'payment_failed',
        reason == PaymentFailureReason.refused
            ? const <String, Object>{'reason': 'refused'}
            : const <String, Object>{'reason': 'unknown'},
      );
}

final class OrderCancelled extends ShopEvent {
  const OrderCancelled() : super('order_cancelled');
}
