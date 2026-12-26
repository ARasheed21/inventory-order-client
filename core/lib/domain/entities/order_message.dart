import 'package:meta/meta.dart';

/// A push message about an order, see `contracts/push/notifications.md`.
@immutable
final class OrderMessage {
  const OrderMessage._(this.orderId);

  /// The order to open. The message can be old, so load it.
  final String orderId;

  /// Longer than any id of the server.
  static const int _maxLength = 255;

  /// Reads the [data] of a message, which comes from outside the app. `null`
  /// when it names no order. The type does not matter: new ones may be added,
  /// and they open their order too.
  static OrderMessage? tryParse(Map<String, String> data) {
    final String id = data['orderId']?.trim() ?? '';
    return id.isEmpty || id.length > _maxLength ? null : OrderMessage._(id);
  }
}
