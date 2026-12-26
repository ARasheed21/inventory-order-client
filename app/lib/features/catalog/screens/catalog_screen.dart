import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/router.dart';
import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../widgets/catalog_filter_bar.dart';
import '../widgets/stock_text.dart';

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

/// Content instead of a list, which can still be pulled down.
class _Message extends StatelessWidget {
  const _Message(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: <Widget>[child],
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

class _ProductList extends ConsumerWidget {
  const _ProductList(this.catalog);

  final Catalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    itemCount: catalog.products.length + 1,
    itemBuilder: (BuildContext context, int index) =>
        index < catalog.products.length
        ? _ProductTile(catalog.products[index])
        : _end(ref.read(catalogNotifierProvider.notifier)),
  );

  Widget _end(CatalogNotifier notifier) => catalog.more.when(
    loading: () => const Loading(),
    data: (bool more) => more
        ? _LoadMore(
            key: ValueKey<int>(catalog.products.length),
            onBuilt: notifier.loadMore,
          )
        : const SizedBox.shrink(),
    error: (Failure failure) =>
        LoadError(message: failure.userMessage, onRetry: notifier.loadMore),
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

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () {
      // Otherwise the keyboard opens again when coming back.
      FocusManager.instance.primaryFocus?.unfocus();
      context.go(AppRoutes.product(product.id));
    },
    title: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppStrings.shop.price(product.price, product.currency)),
        StockText(product),
      ],
    ),
    trailing: const Icon(Icons.chevron_right),
  );
}
