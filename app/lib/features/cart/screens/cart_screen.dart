import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/router.dart';
import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../../../widgets/outdated_note.dart';
import '../../../widgets/product_photo.dart';
import '../../catalog/widgets/stock_text.dart';
import '../../orders/widgets/unpaid_order_link.dart';
import '../widgets/cart_feedback.dart';
import '../widgets/quantity_stepper.dart';

/// The Cart tab: what the customer is about to buy, and what it costs (PRD
/// stories 16 to 21).
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final Failure? failure = await ref
        .read(cartNotifierProvider.notifier)
        .refresh();
    // Without a cart the page itself shows the failure.
    if (failure == null ||
        !context.mounted ||
        ref.read(cartNotifierProvider).dataOrNull == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failure.userMessage)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncState<Cart> state = ref.watch(cartNotifierProvider);
    final Cart? cart = state.dataOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.shell.cart)),
      body: Column(
        children: <Widget>[
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(context, ref),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: state.when(
                  loading: () => const <Widget>[Loading()],
                  data: (Cart cart) => <Widget>[
                    if (cart.outdated) const OutdatedNote(),
                    if (cart.lines.isEmpty) const _Empty(),
                    for (final CartLine line in cart.lines)
                      _Line(line, key: ValueKey<String>(line.id)),
                    // Not beside the total, which has to stay small.
                    if (!cart.isTotalComplete)
                      Text(AppStrings.cart.totalIncomplete),
                    if (cart.obstacle case final CheckoutObstacle obstacle
                        when obstacle != CheckoutObstacle.empty)
                      Text(AppStrings.checkout.reason(obstacle)),
                  ],
                  error: (Failure failure) => <Widget>[
                    LoadError(
                      message: failure.userMessage,
                      onRetry: () => _refresh(context, ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (cart != null && cart.lines.isNotEmpty) _Total(cart),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Column(
      children: <Widget>[
        Text(AppStrings.cart.empty, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => context.go(AppRoutes.shop),
          child: Text(AppStrings.cart.goToShop),
        ),
        const UnpaidOrderLink(),
      ],
    ),
  );
}

class _Line extends ConsumerWidget {
  const _Line(this.line, {super.key});

  final CartLine line;

  static const double _photo = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final Product? product = line.product;
    final String name = product?.name ?? AppStrings.cart.gone;
    final Money? total = line.total;
    CartNotifier cart() => ref.read(cartNotifierProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: <Widget>[
          SizedBox.square(
            dimension: _photo,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ProductPhoto(product?.images.firstOrNull, side: _photo),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: Text(name, style: text.titleMedium)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: AppStrings.cart.remove(name),
                      onPressed: () => unawaited(
                        reportCartChange(context, cart().remove(line.id)),
                      ),
                    ),
                  ],
                ),
                if (product != null)
                  Text(
                    AppStrings.cart.each(
                      AppStrings.shop.price(product.price, product.currency),
                    ),
                  ),
                if (product != null && line.isShort) _Shortage(product),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    QuantityStepper(
                      product: name,
                      quantity: line.quantity,
                      lower: line.lower,
                      higher: line.higher,
                      onChanged: (int quantity) => unawaited(
                        reportCartChange(
                          context,
                          cart().setQuantity(line.id, quantity),
                        ),
                      ),
                    ),
                    if (total != null)
                      Text(
                        AppStrings.shop.price(total.amount, total.currency),
                        style: text.titleMedium,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Why this quantity cannot be ordered.
class _Shortage extends StatelessWidget {
  const _Shortage(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => product.isOutOfStock
      ? StockText(product)
      : Text(
          AppStrings.cart.limit(product.available),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        );
}

class _Total extends StatelessWidget {
  const _Total(this.cart);

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.titleMedium;
    return Material(
      key: const Key('cartTotal'),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final Money total in cart.totals)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Text(AppStrings.cart.total, style: style),
                  Text(
                    AppStrings.shop.price(total.amount, total.currency),
                    style: style,
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const Key('checkOut'),
              onPressed: cart.obstacle == null
                  ? () => context.go(AppRoutes.checkout)
                  : null,
              child: Text(AppStrings.checkout.action),
            ),
          ],
        ),
      ),
    );
  }
}
