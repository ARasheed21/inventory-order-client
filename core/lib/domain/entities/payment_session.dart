import 'package:meta/meta.dart';

/// How a started payment goes on. It says nothing about money yet: only the
/// server knows when an order is paid.
@immutable
sealed class PaymentSession {
  const PaymentSession();
}

/// Opens the checkout screen of the payment service, once.
final class SheetPayment extends PaymentSession {
  const SheetPayment({required this.publicKey, required this.clientSecret});

  final String publicKey;

  /// Never logged, saved or put into an error.
  final String clientSecret;
}

/// Only on development servers without keys: there is no checkout screen, and
/// the order is paid with one request.
final class SimulatedPayment extends PaymentSession {
  const SimulatedPayment();
}
