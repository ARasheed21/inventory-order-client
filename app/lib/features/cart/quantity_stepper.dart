import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// A quantity with minus and plus. A button without a next value is off.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.product,
    required this.quantity,
    required this.lower,
    required this.higher,
    required this.onChanged,
    super.key,
  });

  /// Named by the buttons for screen readers.
  final String product;
  final int quantity;

  /// What minus and plus change the quantity to; `null` turns them off.
  final int? lower;
  final int? higher;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      _button(Icons.remove, AppStrings.cart.fewer(product), lower),
      Text(
        '$quantity',
        semanticsLabel: AppStrings.cart.quantity(quantity),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      _button(Icons.add, AppStrings.cart.more(product), higher),
    ],
  );

  Widget _button(IconData icon, String tooltip, int? next) => IconButton(
    icon: Icon(icon),
    tooltip: tooltip,
    onPressed: next == null ? null : () => onChanged(next),
  );
}
