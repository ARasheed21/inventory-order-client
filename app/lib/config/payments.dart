import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_paymob_sdk/flutter_paymob_sdk.dart';

/// How many payments are on their way. Nothing may get in between.
final NotifierProvider<RunningPayments, int> runningPaymentsProvider =
    NotifierProvider<RunningPayments, int>(RunningPayments.new);

final class RunningPayments extends Notifier<int> {
  @override
  int build() => 0;

  /// Counts [pay] until the server has answered or the page stops waiting,
  /// also when the customer leaves the page.
  Future<void> during(Future<void> Function() pay) async {
    state++;
    try {
      await pay();
    } finally {
      state--;
    }
  }
}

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
