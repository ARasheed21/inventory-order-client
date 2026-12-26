import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/router.dart';

/// Leads back to an order that waits for its payment. Shows nothing without
/// one.
class UnpaidOrderLink extends ConsumerWidget {
  const UnpaidOrderLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Order? order = ref.watch(unpaidOrderProvider).dataOrNull;
    if (order == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        children: <Widget>[
          Text(AppStrings.orders.unpaid, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            key: const Key('openUnpaidOrder'),
            onPressed: () => context.go(AppRoutes.order(order.id)),
            child: Text(AppStrings.orders.openUnpaid),
          ),
        ],
      ),
    );
  }
}
