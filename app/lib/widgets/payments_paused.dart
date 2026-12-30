import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// Why the button below is off.
class PaymentsPaused extends StatelessWidget {
  const PaymentsPaused({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(AppStrings.checkout.paused, key: const Key('paymentsPaused')),
    ),
  );
}
