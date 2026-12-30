import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../../../widgets/outdated_note.dart';
import '../../../widgets/page_end.dart';
import '../../../widgets/shop_notice.dart';
import '../widgets/catalog_filter_bar.dart';
import '../widgets/product_tile.dart';

/// The Shop tab: products to scroll, search and filter (PRD stories 8 to 14).
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  static const double _roomForCategories = 200;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    unawaited(ref.read(categoriesNotifierProvider.notifier).reload());
    final Failure? failure = await ref
        .read(catalogNotifierProvider.notifier)
        .refresh();
    // Without products the page itself shows the failure.
    if (failure == null ||
        !context.mounted ||
        ref.read(catalogNotifierProvider).dataOrNull == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failure.userMessage)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(AppStrings.shell.shop)),
    body: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints space) => Column(
        children: <Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: space.maxHeight),
            child: SingleChildScrollView(
              // A phone on its side has little room above the keyboard.
              child: CatalogFilterBar(
                showCategories: space.maxHeight >= _roomForCategories,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(context, ref),
              child: ref
                  .watch(catalogNotifierProvider)
                  .when(
                    loading: () => const _Message(Loading()),
                    data: (Catalog catalog) => catalog.products.isEmpty
                        ? _Message(_Empty(ref.watch(catalogFilterProvider)))
                        : _ProductList(catalog),
                    error: (Failure failure) => _Message(
                      LoadError(
                        message: failure.userMessage,
                        onRetry: () => _refresh(context, ref),
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The notice scrolls with the products, so that a long one leaves room.
const EdgeInsets _noticeMargin = EdgeInsets.fromLTRB(
  AppSpacing.md,
  AppSpacing.md,
  AppSpacing.md,
  0,
);

/// Content instead of a list, which can still be pulled down.
class _Message extends StatelessWidget {
  const _Message(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: <Widget>[
      const ShopNotice(margin: _noticeMargin),
      child,
    ],
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.filter);

  final ProductFilter filter;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xl),
    child: Text(
      filter == const ProductFilter()
          ? AppStrings.shop.noProducts
          : AppStrings.shop.nothingFound,
      textAlign: TextAlign.center,
    ),
  );
}

/// A grid of products, or a list when the text is so large that it would not
/// fit into a column.
class _ProductList extends ConsumerWidget {
  const _ProductList(this.catalog);

  final Catalog catalog;

  static const double _columnWidth = 200;
  static const double _largestTextInGrid = 1.5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Product> products = catalog.products;
    final bool asList =
        MediaQuery.textScalerOf(context).scale(1) > _largestTextInGrid;
    // Outside the scroll view, so that scrolling does not build the tiles again.
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints space) {
        final double screen = space.maxWidth;
        final double width = screen - 2 * AppSpacing.md;
        final int columns = asList ? 1 : max(2, screen ~/ _columnWidth);
        final double column = (width - (columns - 1) * AppSpacing.md) / columns;
        final int rows = (products.length / columns).ceil();
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: <Widget>[
            const SliverToBoxAdapter(child: ShopNotice(margin: _noticeMargin)),
            if (catalog.outdated) const SliverOutdatedNote(),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList.builder(
                itemCount: rows + 1,
                itemBuilder: (BuildContext context, int row) {
                  if (row == rows) {
                    return PageEnd(
                      more: catalog.more,
                      count: products.length,
                      onMore: ref
                          .read(catalogNotifierProvider.notifier)
                          .loadMore,
                    );
                  }
                  final Iterable<Product> inRow = products
                      .skip(row * columns)
                      .take(columns);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: asList
                        ? ProductTile.inList(inRow.single)
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.md,
                            children: <Widget>[
                              for (final Product product in inRow)
                                SizedBox(
                                  width: column,
                                  child: ProductTile(product, width: column),
                                ),
                            ],
                          ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
