import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Spinner in place of content that is on its way.
class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: AppStrings.common.loading,
      ),
    ),
  );
}
