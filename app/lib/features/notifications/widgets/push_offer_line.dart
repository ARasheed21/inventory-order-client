import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../push_registration.dart';

/// Offers a message when the order moves on, where the customer sees what it
/// is good for. Shows nothing when messages are on or impossible.
class PushOfferLine extends ConsumerWidget {
  const PushOfferLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PushOffer offer = ref.watch(pushRegistrationProvider);
    if (offer == PushOffer.nothing) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Text(
            offer == PushOffer.turnOn
                ? AppStrings.push.offer
                : AppStrings.push.blocked,
          ),
          if (offer == PushOffer.turnOn)
            TextButton(
              key: const Key('turnOnPush'),
              onPressed: () => unawaited(
                ref.read(pushRegistrationProvider.notifier).turnOn(),
              ),
              child: Text(AppStrings.push.turnOn),
            ),
        ],
      ),
    );
  }
}
