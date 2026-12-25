import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import 'cart_feedback.dart';
import 'quantity_stepper.dart';

/// Chooses a quantity of [product] and puts it into the cart (PRD story 15).
class AddToCart extends ConsumerStatefulWidget {
  const AddToCart(this.product, {super.key});

  final Product product;

  @override
  ConsumerState<AddToCart> createState() => _AddToCartState();
}

class _AddToCartState extends ConsumerState<AddToCart> {
  int _quantity = 1;

  /// Loading until the server answered.
  AsyncState<void> _adding = const AsyncState<void>.data(null);

  Future<void> _add(int quantity) async {
    setState(() => _adding = const AsyncState<void>.loading());
    final Failure? failure = await reportCartChange(
      context,
      ref.read(cartNotifierProvider.notifier).add(widget.product, quantity),
      success: AppStrings.cart.added(widget.product.name),
    );
    if (!mounted) return;
    setState(() {
      _adding = const AsyncState<void>.data(null);
      if (failure == null) _quantity = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int inCart =
        ref
            .watch(cartNotifierProvider)
            .dataOrNull
            ?.quantityOf(widget.product.id) ??
        0;
    final int left = max(0, widget.product.available - inCart);
    // Fewer may be left than when the customer chose.
    final int quantity = min(_quantity, max(1, left));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (inCart > 0) Text(AppStrings.cart.inCart(inCart)),
        if (!widget.product.isOutOfStock) ...<Widget>[
          if (left == 0) Text(AppStrings.cart.allInCart),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              QuantityStepper(
                product: widget.product.name,
                quantity: quantity,
                lower: quantity > 1 && !_adding.isLoading ? quantity - 1 : null,
                higher: quantity < left && !_adding.isLoading
                    ? quantity + 1
                    : null,
                onChanged: (int next) => setState(() => _quantity = next),
              ),
              _AddButton(
                key: const Key('addToCart'),
                isAdding: _adding.isLoading,
                onPressed: left == 0 ? null : () => unawaited(_add(quantity)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.isAdding,
    required this.onPressed,
    super.key,
  });

  final bool isAdding;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: isAdding ? null : onPressed,
    icon: isAdding
        ? SizedBox.square(
            dimension: AppSpacing.md,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: AppStrings.common.loading,
            ),
          )
        : const Icon(Icons.add_shopping_cart),
    label: Text(AppStrings.cart.add),
  );
}
