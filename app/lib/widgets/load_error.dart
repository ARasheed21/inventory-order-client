import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Says why content is missing and lets the customer try again.
class LoadError extends StatelessWidget {
  const LoadError({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        TextButton(onPressed: onRetry, child: Text(AppStrings.common.retry)),
      ],
    ),
  );
}
