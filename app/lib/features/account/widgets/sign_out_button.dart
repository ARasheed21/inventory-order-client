import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

/// Ends the session; the route guard then opens the login page.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutlinedButton.icon(
    key: const Key('signOutButton'),
    onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
    icon: const Icon(Icons.logout),
    label: Text(AppStrings.common.signOut),
  );
}
