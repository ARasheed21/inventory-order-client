import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/product.dart';
import '../../domain/failures.dart';
import '../async_state.dart';
import '../shop_event.dart';
import 'analytics_provider.dart';
import 'catalog_provider.dart';

part 'product_provider.g.dart';

/// What the product page shows.
@immutable
final class ProductDetails {
  const ProductDetails(this.product, {this.outdated = false});

  final Product product;

  /// Whether loading the current product failed, so that price and
  /// availability may have changed.
  final bool outdated;
}

/// One product. Starts with what the list already knows about it, and loads
/// the current state right away.
@riverpod
class ProductNotifier extends _$ProductNotifier {
  /// The running load; only its answer counts.
  Object? _running;

  /// Whether this visit was counted.
  bool _isCounted = false;

  @override
  AsyncState<ProductDetails> build(String id) {
    final Object first = _running = Object();
    _isCounted = false;
    ref.onDispose(() => _running = null);
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(refresh());
    });
    final Product? known = ref.read(productRepositoryProvider).known(id);
    return known == null
        ? const AsyncState<ProductDetails>.loading()
        : AsyncState<ProductDetails>.data(ProductDetails(known));
  }

  Future<void> refresh() async {
    final Object load = _running = Object();
    if (state.dataOrNull case final ProductDetails known) {
      _count(known.product);
    } else {
      state = const AsyncState<ProductDetails>.loading();
    }
    final Either<Failure, Product> result = await ref
        .read(productRepositoryProvider)
        .fetch(id);
    if (!identical(_running, load)) return;
    result.fold((Failure failure) {
      if (failure is NotFoundFailure) _updateList(null);
    }, _updateList);
    state = result.fold((Failure failure) {
      final Product? shown = state.dataOrNull?.product;
      return shown == null || failure is NotFoundFailure
          ? AsyncState<ProductDetails>.error(failure)
          : AsyncState<ProductDetails>.data(
              ProductDetails(shown, outdated: true),
            );
    }, (Product p) => AsyncState<ProductDetails>.data(ProductDetails(p)));
    if (state.dataOrNull case final ProductDetails shown) _count(shown.product);
  }

  void _count(Product product) {
    if (_isCounted) return;
    _isCounted = true;
    ref.read(analyticsProvider).track(ProductViewed(product));
  }

  /// Keeps an open product list in step with this page.
  void _updateList(Product? current) {
    if (ref.exists(catalogNotifierProvider)) {
      ref.read(catalogNotifierProvider.notifier).update(id, current);
    }
  }
}
