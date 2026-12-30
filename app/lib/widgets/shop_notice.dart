import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/remote_settings.dart';

/// What the shop tells everyone, such as late deliveries. Usually nothing.
class ShopNotice extends ConsumerWidget {
  const ShopNotice({this.margin = EdgeInsets.zero, super.key});

  /// Only when there is a notice.
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String notice = ref.watch(shopNoticeProvider).trim();
    if (notice.isEmpty) return const SizedBox.shrink();
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: margin,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          notice,
          key: const Key('shopNotice'),
          style: TextStyle(color: scheme.onSecondaryContainer),
        ),
      ),
    );
  }
}
