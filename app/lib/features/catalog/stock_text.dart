import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// How many units can be ordered, or that there are none (PRD stories 12, 13).
class StockText extends StatelessWidget {
  const StockText(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) => product.isOutOfStock
      ? Text(
          AppStrings.shop.outOfStock,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        )
      : Text(AppStrings.shop.available(product.available));
}
