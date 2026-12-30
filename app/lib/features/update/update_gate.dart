import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/payments.dart';
import '../../config/remote_settings.dart';
import 'screens/update_screen.dart';

/// Covers the pages when this app is too old. They stay as they are below, and
/// a payment that is on its way ends first.
class UpdateGate extends ConsumerWidget {
  const UpdateGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isClosed =
        ref.watch(updateRequiredProvider) &&
        ref.watch(runningPaymentsProvider) == 0;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeFocus(
          excluding: isClosed,
          child: ExcludeSemantics(excluding: isClosed, child: child),
        ),
        if (isClosed) const UpdateScreen(),
      ],
    );
  }
}
