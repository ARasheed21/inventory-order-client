import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Says that what is on screen could not be loaded again.
class OutdatedNote extends StatelessWidget {
  const OutdatedNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      children: <Widget>[
        const Icon(Icons.cloud_off_outlined),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(AppStrings.common.staleData)),
      ],
    ),
  );
}

/// The same above a list that scrolls.
class SliverOutdatedNote extends StatelessWidget {
  const SliverOutdatedNote({super.key});

  @override
  Widget build(BuildContext context) => const SliverPadding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md,
      0,
    ),
    sliver: SliverToBoxAdapter(child: OutdatedNote()),
  );
}
