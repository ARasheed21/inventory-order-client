import 'package:core/core.dart';
import 'package:flutter_paymob_sdk/flutter_paymob_sdk.dart';

/// The checkout screen of Paymob. Nothing else in the app knows Paymob.
final class PaymobSheet implements PaymentSheet {
  const PaymobSheet();

  @override
  Future<PaymentSheetResult> open(SheetPayment payment) async {
    // It never throws. Its texts can hold details of the payment, so they are
    // neither shown nor logged.
    final PaymobPaymentResult result = await PaymobService().payWithPaymob(
      publicKey: payment.publicKey,
      clientSecret: payment.clientSecret,
      customization: PaymobCustomization(
        appName: AppStrings.common.appName,
        // On by default. The shop does not keep cards.
        showSaveCard: false,
        saveCardDefault: false,
      ),
    );
    return switch (result.status) {
      PaymentStatus.successful => PaymentSheetResult.completed,
      PaymentStatus.pending => PaymentSheetResult.pending,
      PaymentStatus.failure => PaymentSheetResult.failed,
      PaymentStatus.cancelled => PaymentSheetResult.closed,
    };
  }
}
