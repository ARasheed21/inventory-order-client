import 'package:flutter/material.dart';

import 'button_spinner.dart';

/// Full-width button that turns off and spins while [loading].
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    required this.label,
    required this.loading,
    required this.onPressed,
    this.isMain = true,
    super.key,
  });

  final String label;
  final bool loading;

  /// `null` turns the button off.
  final VoidCallback? onPressed;

  /// Whether this is what the page is for. Anything else is less prominent.
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onPressed = loading ? null : this.onPressed;
    final Widget child = loading ? const ButtonSpinner() : Text(label);
    return SizedBox(
      width: double.infinity,
      child: isMain
          ? FilledButton(onPressed: onPressed, child: child)
          : OutlinedButton(onPressed: onPressed, child: child),
    );
  }
}
