import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/product.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/product_repository.dart';
import '../async_state.dart';
import '../injection.dart';

part 'catalog_provider.g.dart';

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
ProductRepository productRepository(Ref ref) => getIt<ProductRepository>();

/// What the customer searches for in the shop. Changing it starts the
/// product list again.
@riverpod
class CatalogFilter extends _$CatalogFilter {
  @override
  ProductFilter build() => const ProductFilter();

  /// The same search and category again keeps the list that is loaded.
  @override
  bool updateShouldNotify(ProductFilter previous, ProductFilter next) =>
      previous != next;

  void search(String text) =>
      state = ProductFilter(search: text.trim(), category: state.category);

  /// `null` shows every category.
  void category(String? category) =>
      state = ProductFilter(search: state.search, category: category);
}

/// The products loaded so far.
@immutable
final class Catalog {
  const Catalog({required this.products, required this.more});

  final List<Product> products;

  /// Whether there are more products to load. Loading while the next page is
  /// on its way, and an error when it failed.
  final AsyncState<bool> more;
}

/// The product list for the current [CatalogFilter], page by page.
@riverpod
class CatalogNotifier extends _$CatalogNotifier {
  /// The running load. Only its answer counts, not one of a load that was
  /// replaced or of a page that is closed.
  Object? _running;
  Future<Failure?>? _refreshing;
  int _nextPage = 0;

  @override
  AsyncState<Catalog> build() {
    ref.watch(catalogFilterProvider);
    final Object first = _running = Object();
    ref.onDispose(() => _running = _refreshing = null);
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(refresh());
    });
    return const AsyncState<Catalog>.loading();
  }

  /// Loads the first page again. Products on screen stay there until the
  /// answer arrives, also when it is a failure, which is then returned.
  Future<Failure?> refresh() => _refreshing ??= _loadFirstPage();

  Future<Failure?> _loadFirstPage() async {
    final Object load = _running = Object();
    if (state.dataOrNull == null) {
      state = const AsyncState<Catalog>.loading();
    }
    final Either<Failure, ProductPage> result = await ref
        .read(productRepositoryProvider)
        .list(ref.read(catalogFilterProvider));
    if (!identical(_running, load)) return null;
    _refreshing = null;
    final Catalog? shown = state.dataOrNull;
    return result.fold(
      (Failure failure) {
        if (shown == null) {
          state = AsyncState<Catalog>.error(failure);
        } else if (shown.more.isLoading) {
          // This refresh replaced the next page, so that can be loaded again.
          _show(shown.products, const AsyncState<bool>.data(true));
        }
        return failure;
      },
      (ProductPage page) {
        _nextPage = 1;
        _show(page.products, AsyncState<bool>.data(page.hasMore));
        return null;
      },
    );
  }

  /// Adds the next page, if there is one and it is not loading already.
  Future<void> loadMore() async {
    // A new filter or refresh may have started while this one was waiting.
    while (_refreshing != null) {
      await _refreshing;
    }
    if (_running == null) return;
    final Catalog? shown = state.dataOrNull;
    if (shown == null ||
        shown.more.isLoading ||
        shown.more.dataOrNull == false) {
      return;
    }
    final Object load = _running = Object();
    _show(shown.products, const AsyncState<bool>.loading());
    final Either<Failure, ProductPage> result = await ref
        .read(productRepositoryProvider)
        .list(ref.read(catalogFilterProvider), page: _nextPage);
    if (!identical(_running, load)) return;
    // The product page may have changed the list in the meantime.
    final List<Product> products = state.dataOrNull!.products;
    result.fold(
      (Failure failure) => _show(products, AsyncState<bool>.error(failure)),
      (ProductPage page) {
        _nextPage++;
        // A product added in the meantime pushes others to the next page.
        final Set<String> ids = <String>{
          for (final Product p in products) p.id,
        };
        _show(<Product>[
          ...products,
          for (final Product p in page.products)
            if (ids.add(p.id)) p,
        ], AsyncState<bool>.data(page.hasMore));
      },
    );
  }

  /// Shows the [current] state of one product, or drops it when it is gone.
  void update(String id, Product? current) {
    final Catalog? shown = state.dataOrNull;
    if (shown == null) return;
    _show(<Product>[
      for (final Product p in shown.products)
        if (p.id != id) p else ?current,
    ], shown.more);
  }

  void _show(List<Product> products, AsyncState<bool> more) =>
      state = AsyncState<Catalog>.data(
        Catalog(products: List<Product>.unmodifiable(products), more: more),
      );
}

/// The categories a customer can choose from.
@riverpod
class CategoriesNotifier extends _$CategoriesNotifier {
  Object? _running;

  @override
  AsyncState<List<String>> build() {
    final Object first = _running = Object();
    ref.onDispose(() => _running = null);
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(reload());
    });
    return const AsyncState<List<String>>.loading();
  }

  /// Loads the categories again; those on screen stay when that fails.
  Future<void> reload() async {
    final Object load = _running = Object();
    if (state.dataOrNull == null) {
      state = const AsyncState<List<String>>.loading();
    }
    final Either<Failure, List<String>> result = await ref
        .read(productRepositoryProvider)
        .categories();
    if (!identical(_running, load)) return;
    result.fold((Failure failure) {
      if (state.dataOrNull == null) {
        state = AsyncState<List<String>>.error(failure);
      }
    }, (List<String> all) => state = AsyncState<List<String>>.data(all));
  }
}
