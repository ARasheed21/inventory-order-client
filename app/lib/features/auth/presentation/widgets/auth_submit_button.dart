import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Full-width form button that turns off and spins while [loading].
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    required this.label,
    required this.loading,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool loading;

  /// `null` turns the button off.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? SizedBox.square(
              dimension: AppSpacing.md,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: AppStrings.common.loading,
              ),
            )
          : Text(label),
    ),
  );
}
