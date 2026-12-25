import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Error message above a form.
class FormBanner extends StatelessWidget {
  const FormBanner(this.message, {this.spoken, super.key});

  final String message;

  /// What a screen reader says instead of [message].
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      label: spoken,
      excludeSemantics: spoken != null,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          message,
          key: const Key('banner'),
          style: TextStyle(color: scheme.onErrorContainer),
        ),
      ),
    );
  }
}
