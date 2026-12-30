import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import '../../../config/payments.dart';
import '../../../config/remote_settings.dart';
import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../../../widgets/on_resume.dart';
import '../../../widgets/outdated_note.dart';
import '../../../widgets/payments_paused.dart';
import '../../../widgets/submit_button.dart';
import '../../notifications/widgets/push_offer_line.dart';
import '../widgets/order_timeline.dart';

/// One order: how long it can be paid, paying, cancelling, and what is in it
/// (PRD stories 22 to 31).
class OrderScreen extends ConsumerWidget {
  const OrderScreen({required this.id, super.key});

  final String id;

  Future<void> _refresh(WidgetRef ref) => Future.wait(<Future<void>>[
    ref.read(orderNotifierProvider(id).notifier).refresh(),
    // It is not there while the order itself is not.
    if (ref.exists(orderTimelineNotifierProvider(id)))
      ref.read(orderTimelineNotifierProvider(id).notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) => OnResume(
    onResume: () => unawaited(_refresh(ref)),
    child: Scaffold(
      appBar: AppBar(title: Text(AppStrings.orders.title)),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: ref
              .watch(orderNotifierProvider(id))
              .when(
                loading: () => const <Widget>[Loading()],
                // Watched here, because the list drops rows out of sight.
                data: (OrderView view) => _content(
                  view,
                  ref.watch(orderTimelineNotifierProvider(id)),
                  () => unawaited(
                    ref
                        .read(orderTimelineNotifierProvider(id).notifier)
                        .refresh(),
                  ),
                ),
                error: (Failure failure) => <Widget>[
                  LoadError(
                    message: failure.userMessage,
                    onRetry: () => unawaited(_refresh(ref)),
                  ),
                ],
              ),
        ),
      ),
    ),
  );

  List<Widget> _content(
    OrderView view,
    AsyncState<List<OrderStep>> timeline,
    VoidCallback retryTimeline,
  ) {
    final Order order = view.order;
    final bool waits = order.status == OrderStatus.pending && !view.timeIsOver;
    return <Widget>[
      if (view.outdated) const OutdatedNote(),
      _Status(view),
      if (waits) ...<Widget>[
        _TimeLeft(view.secondsLeft),
        _Actions(view, orderNotifierProvider(id)),
      ],
      if (waits ||
          order.status == OrderStatus.paid ||
          order.status == OrderStatus.shipped)
        const PushOfferLine(),
      const Divider(height: AppSpacing.xl),
      _Number(order.id),
      const SizedBox(height: AppSpacing.md),
      _Products(order),
      if (order.address case final Address address) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        _Address(address),
      ],
      const SizedBox(height: AppSpacing.md),
      OrderTimeline(timeline, onRetry: retryTimeline),
    ];
  }
}

/// Where the order stands, and why.
class _Status extends StatelessWidget {
  const _Status(this.view);

  final OrderView view;

  static String? _explain(OrderView view) => switch (view.problem) {
    _ when view.action == OrderAction.confirming =>
      AppStrings.orders.confirming,
    _ when view.action == OrderAction.checking => AppStrings.orders.checking,
    OrderProblem.paymentUnconfirmed => AppStrings.orders.paymentUnconfirmed,
    // Without time left, paying again is not possible.
    OrderProblem.paymentPending =>
      view.canPay
          ? AppStrings.orders.paymentPending
          : AppStrings.orders.paymentUnconfirmed,
    OrderProblem.paymentTooLate => AppStrings.orders.paymentTooLate,
    // Unknown comes first: nobody can say yet that nothing was paid.
    OrderProblem.paymentUnknown =>
      view.canPay
          ? AppStrings.orders.paymentUnknown
          : AppStrings.orders.paymentUnknownLate,
    OrderProblem.cancelUnknown => AppStrings.orders.cancelUnknown,
    _ when view.timeIsOver => AppStrings.orders.timeIsOver,
    OrderProblem.paymentFailed => AppStrings.orders.paymentFailed,
    OrderProblem.paymentRefused => AppStrings.orders.paymentRefused,
    OrderProblem.cancelFailed => AppStrings.orders.cancelFailed,
    OrderProblem.cancelTooLate => AppStrings.orders.cancelTooLate,
    null => switch (view.order.status) {
      OrderStatus.pending => AppStrings.orders.reserved,
      OrderStatus.paid => AppStrings.orders.thanks,
      OrderStatus.cancelled => AppStrings.orders.cancelled,
      OrderStatus.shipped ||
      OrderStatus.delivered ||
      OrderStatus.unknown => null,
    },
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final OrderStatus status = view.order.status;
    final String? explanation = _explain(view);
    final bool isBad = switch (view.problem) {
      OrderProblem.paymentUnconfirmed || OrderProblem.paymentPending => false,
      null => view.timeIsOver,
      _ => true,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // It does not wait for a payment any more, even if the server has
        // not cancelled it yet.
        if (status != OrderStatus.pending || !view.timeIsOver)
          Text(
            AppStrings.orders.status(status),
            key: const Key('orderStatus'),
            style: theme.textTheme.headlineSmall,
          ),
        if (explanation != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(
                explanation,
                key: const Key('orderExplanation'),
                style: isBad ? TextStyle(color: theme.colorScheme.error) : null,
              ),
            ),
          ),
      ],
    );
  }
}

class _TimeLeft extends StatelessWidget {
  const _TimeLeft(this.seconds);

  /// `null` until the server has said.
  final int? seconds;

  @override
  Widget build(BuildContext context) {
    final int? seconds = this.seconds;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: seconds == null
          ? Text(AppStrings.orders.checkingTime)
          : Semantics(
              label: AppStrings.orders.spokenTimeLeft(seconds),
              excludeSemantics: true,
              child: Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(AppStrings.orders.timeLeft),
                  Text(
                    AppStrings.orders.clock(seconds),
                    key: const Key('timeLeft'),
                    style: text.headlineSmall?.copyWith(
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions(this.view, this.provider);

  final OrderView view;
  final OrderNotifierProvider provider;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final OrderNotifier order = ref.read(provider.notifier);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(AppStrings.orders.cancelQuestion),
        content: Text(AppStrings.orders.cancelExplanation),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.orders.keep),
          ),
          TextButton(
            key: const Key('confirmCancel'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.orders.cancel),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await order.cancel();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A payment that has started goes on.
    final bool isPaused = view.canPay && !ref.watch(paymentsEnabledProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (isPaused) const PaymentsPaused(),
        SubmitButton(
          key: const Key('payOrder'),
          label: AppStrings.orders.pay(switch (view.order.total) {
            final Money total => AppStrings.shop.price(
              total.amount,
              total.currency,
            ),
            null => null,
          }),
          loading: switch (view.action) {
            OrderAction.paying ||
            OrderAction.confirming ||
            OrderAction.checking => true,
            OrderAction.cancelling || null => false,
          },
          onPressed: view.canPay && !isPaused
              ? () => unawaited(
                  ref
                      .read(runningPaymentsProvider.notifier)
                      .during(ref.read(provider.notifier).pay),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        SubmitButton(
          key: const Key('cancelOrder'),
          label: AppStrings.orders.cancel,
          isMain: false,
          loading: view.action == OrderAction.cancelling,
          onPressed: view.canCancel
              ? () => unawaited(_cancel(context, ref))
              : null,
        ),
      ],
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.id);

  final String id;

  Future<void> _copy(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: id));
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(AppStrings.orders.numberCopied)));
  }

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppStrings.orders.number,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(id),
          ],
        ),
      ),
      IconButton(
        icon: const Icon(Icons.copy),
        tooltip: AppStrings.orders.copyNumber,
        onPressed: () => unawaited(_copy(context)),
      ),
    ],
  );
}

class _Products extends StatelessWidget {
  const _Products(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(AppStrings.orders.items, style: text.bodySmall),
        for (final OrderLine line in order.lines)
          _amount(AppStrings.orders.line(line.quantity, line.name), line.total),
        const SizedBox(height: AppSpacing.sm),
        if (order.total != null)
          _amount(AppStrings.cart.total, order.total, text.titleMedium),
      ],
    );
  }

  static Widget _amount(String label, Money? amount, [TextStyle? style]) =>
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.md,
        children: <Widget>[
          Text(label, style: style),
          if (amount != null)
            Text(
              AppStrings.shop.price(amount.amount, amount.currency),
              style: style,
            ),
        ],
      );
}

class _Address extends StatelessWidget {
  const _Address(this.address);

  final Address address;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        AppStrings.orders.deliverTo,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (address.recipientName case final String name) Text(name),
      if (address.phone case final String phone) Text(phone),
      Text(address.street),
      Text(address.city),
      if (address.state case final String state) Text(state),
      if (address.postalCode case final String code) Text(code),
      Text(address.country),
    ],
  );
}
