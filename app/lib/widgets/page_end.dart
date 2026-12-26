import 'dart:async';

import 'package:flutter/material.dart';

import 'package:core/core.dart';

import 'load_error.dart';
import 'loading.dart';

/// The last row of a list that loads page by page.
class PageEnd extends StatelessWidget {
  const PageEnd({
    required this.more,
    required this.count,
    required this.onMore,
    super.key,
  });

  /// Whether there is another page.
  final AsyncState<bool> more;

  /// How many rows are above this one.
  final int count;

  /// Loads the next page.
  final Future<void> Function() onMore;

  @override
  Widget build(BuildContext context) => more.when(
    loading: () => const Loading(),
    data: (bool more) => more
        ? _LoadMore(key: ValueKey<int>(count), onBuilt: onMore)
        : const SizedBox.shrink(),
    error: (Failure failure) =>
        LoadError(message: failure.userMessage, onRetry: onMore),
  );
}

/// Asks for the next page as soon as the list builds it, which is shortly
/// before it scrolls into view, or at once when the list is short.
class _LoadMore extends StatefulWidget {
  const _LoadMore({required this.onBuilt, super.key});

  final Future<void> Function() onBuilt;

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    // Providers cannot change while widgets are being built.
    scheduleMicrotask(widget.onBuilt);
  }

  @override
  Widget build(BuildContext context) => const Loading();
}
