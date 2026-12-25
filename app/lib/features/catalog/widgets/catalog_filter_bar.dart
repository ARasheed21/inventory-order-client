import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

/// Search field and category chips above the product list.
class CatalogFilterBar extends StatelessWidget {
  const CatalogFilterBar({this.showCategories = true, super.key});

  final bool showCategories;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const _SearchField(),
      if (showCategories) const _CategoryChips(),
    ],
  );
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  static const Duration _pause = Duration(milliseconds: 400);

  final TextEditingController _text = TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  /// Waits for a pause in typing, so that not every key is a request.
  void _searchSoon(String _) {
    _timer?.cancel();
    _timer = Timer(_pause, _searchNow);
  }

  void _searchNow() {
    _timer?.cancel();
    ref.read(catalogFilterProvider.notifier).search(_text.text);
  }

  void _clear() {
    _text.clear();
    _searchNow();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.sm,
    ),
    child: ListenableBuilder(
      listenable: _text,
      builder: (BuildContext context, _) => TextField(
        key: const Key('productSearch'),
        controller: _text,
        onChanged: _searchSoon,
        onSubmitted: (_) => _searchNow(),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          // A label, because screen readers lose a hint once there is text.
          labelText: AppStrings.shop.searchHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _text.text.isEmpty
              ? null
              : IconButton(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear),
                  tooltip: AppStrings.shop.clearSearch,
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    ),
  );
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(categoriesNotifierProvider)
      .when(
        loading: () => const SizedBox.shrink(),
        data: (List<String> categories) => _chips(ref, categories),
        error: (_) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(child: Text(AppStrings.shop.categoriesFailed)),
              TextButton(
                onPressed: () =>
                    ref.read(categoriesNotifierProvider.notifier).reload(),
                child: Text(AppStrings.common.retry),
              ),
            ],
          ),
        ),
      );

  Widget _chips(WidgetRef ref, List<String> categories) {
    final String? chosen = ref.watch(catalogFilterProvider).category;
    // The chosen one stays visible, also when its last product is gone.
    final List<String?> all = <String?>[
      null,
      ...categories,
      if (chosen != null && !categories.contains(chosen)) chosen,
    ];
    if (all.length == 1) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: <Widget>[
          for (final String? category in all)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(category ?? AppStrings.shop.allCategories),
                selected: category == chosen,
                onSelected: (_) =>
                    ref.read(catalogFilterProvider.notifier).category(category),
              ),
            ),
        ],
      ),
    );
  }
}
