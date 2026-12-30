import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// Asks for a newer version of the app. There is no way around it.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    // Not a Scaffold, which would also show the messages of the pages below.
    return Material(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              spacing: AppSpacing.md,
              children: <Widget>[
                const Icon(Icons.system_update, size: AppSpacing.xl * 2),
                Semantics(
                  header: true,
                  child: Text(
                    AppStrings.update.title,
                    style: text.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                Text(AppStrings.update.body, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
