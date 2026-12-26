import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import 'moment.dart';

/// What happened to an order so far, and when (PRD story 31).
class OrderTimeline extends ConsumerWidget {
  const OrderTimeline(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        AppStrings.orders.timeline,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      ...ref
          .watch(orderTimelineNotifierProvider(id))
          .when(
            loading: () => const <Widget>[Loading()],
            data: (List<OrderStep> steps) => <Widget>[
              for (final OrderStep step in steps) _Step(step),
            ],
            error: (Failure failure) => <Widget>[
              LoadError(
                message: failure.userMessage,
                onRetry: () => unawaited(
                  ref
                      .read(orderTimelineNotifierProvider(id).notifier)
                      .refresh(),
                ),
              ),
            ],
          ),
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step(this.step);

  final OrderStep step;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            step.status == OrderStatus.cancelled
                ? Icons.cancel_outlined
                : Icons.check_circle_outline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppStrings.orders.step(step.status),
                  key: Key('step-${step.status.name}'),
                ),
                Text(
                  formatMoment(context, step.at),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
