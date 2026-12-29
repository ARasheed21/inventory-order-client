import '../entities/payment_session.dart';

/// What the customer did on the checkout screen, as far as the screen knows.
/// It only decides what the app shows next, never whether an order is paid.
enum PaymentSheetResult {
  /// The payment went through, says the screen.
  completed,

  /// The payment was made, but its result is still to come.
  pending,

  /// The payment was refused, or the screen did not open.
  failed,

  /// The customer closed the screen.
  closed,
}

/// The checkout screen of the payment service. Card details stay in there.
abstract interface class PaymentSheet {
  /// Opens it and waits until it is closed. Never throws.
  Future<PaymentSheetResult> open(SheetPayment payment);
}

/// For clients that cannot take real payments.
final class NoPaymentSheet implements PaymentSheet {
  const NoPaymentSheet();

  @override
  Future<PaymentSheetResult> open(SheetPayment payment) async =>
      PaymentSheetResult.failed;
}
