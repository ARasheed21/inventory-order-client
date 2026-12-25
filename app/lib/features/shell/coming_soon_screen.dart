import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Holds the place of a tab until its own phase builds it.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    required this.title,
    required this.body,
    required this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String body;
  final IconData icon;

  /// Shown below the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: AppSpacing.xl * 2,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.shell.comingSoon,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                body,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
