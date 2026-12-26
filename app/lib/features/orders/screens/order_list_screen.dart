import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/router.dart';
import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../../../widgets/on_resume.dart';
import '../../../widgets/outdated_note.dart';
import '../../../widgets/page_end.dart';
import '../widgets/moment.dart';

/// The Orders tab: every order of the customer, newest first (PRD stories 28
/// to 30).
class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() =>
        ref.read(orderListNotifierProvider.notifier).refresh();
    return OnResume(
      onResume: () => unawaited(refresh()),
      child: Scaffold(
        appBar: AppBar(title: Text(AppStrings.shell.orders)),
        body: RefreshIndicator(
          onRefresh: refresh,
          child: ref
              .watch(orderListNotifierProvider)
              .when(
                loading: () => _page(const Loading()),
                data: (OrderList list) => list.orders.isEmpty
                    ? _page(_Empty(outdated: list.outdated))
                    : _Orders(list),
                error: (Failure failure) => _page(
                  LoadError(
                    message: failure.userMessage,
                    onRetry: () => unawaited(refresh()),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  /// Content instead of orders, which can still be pulled down.
  static Widget _page(Widget child) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: <Widget>[child],
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.outdated});

  final bool outdated;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(
      children: <Widget>[
        if (outdated) const OutdatedNote(),
        Text(AppStrings.orders.none, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => context.go(AppRoutes.shop),
          child: Text(AppStrings.cart.goToShop),
        ),
      ],
    ),
  );
}

class _Orders extends ConsumerWidget {
  const _Orders(this.list);

  final OrderList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: <Widget>[
      if (list.outdated)
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          sliver: SliverToBoxAdapter(child: OutdatedNote()),
        ),
      SliverList.builder(
        itemCount: list.orders.length + 1,
        itemBuilder: (BuildContext context, int index) =>
            index < list.orders.length
            ? _OrderTile(list.orders[index])
            : PageEnd(
                more: list.more,
                count: list.orders.length,
                onMore: ref.read(orderListNotifierProvider.notifier).loadMore,
              ),
      ),
    ],
  );
}

class _OrderTile extends StatelessWidget {
  const _OrderTile(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final DateTime? placedAt = order.placedAt;
    final Money? total = order.total;
    final TextTheme text = Theme.of(context).textTheme;
    return ListTile(
      key: ValueKey<String>(order.id),
      onTap: () => context.go(AppRoutes.order(order.id)),
      title: Text(
        <String>[
          for (final OrderLine line in order.lines)
            AppStrings.orders.line(line.quantity, line.name),
        ].join(', '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (placedAt != null) Text(formatMoment(context, placedAt)),
          if (total != null)
            Text(AppStrings.shop.price(total.amount, total.currency)),
          Text(
            order.isTooLateToPay
                ? AppStrings.orders.notPaid
                : AppStrings.orders.status(order.status),
            style: text.labelLarge,
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
