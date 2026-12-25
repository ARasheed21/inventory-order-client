import 'package:flutter/material.dart';

import 'package:core/core.dart';

/// Small spinner inside a button whose action is running.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSpacing.md,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      semanticsLabel: AppStrings.common.loading,
    ),
  );
}
