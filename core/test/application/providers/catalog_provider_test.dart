import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod/riverpod.dart';
import 'package:test/test.dart';

import '../../support/fake_product_repository.dart';

void main() {
  late FakeProductRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeProductRepository();
    container = ProviderContainer(
      overrides: <Override>[
        productRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
  });

  group('CatalogNotifier', () {
    late CatalogNotifier notifier;

    AsyncState<Catalog> state() => container.read(catalogNotifierProvider);
    List<String> shown() => state().dataOrNull!.products
        .map((Product p) => p.id.substring(2))
        .toList();

    setUp(() async {
      container.listen(catalogNotifierProvider, (_, _) {});
      notifier = container.read(catalogNotifierProvider.notifier);
      await pumpEventQueue();
    });

    test('loads the first page', () async {
      expect(state().isLoading, isTrue);
      expect(repository.requests.single.page, 0);

      await repository.requests.single.answer(pageOf(1, 3));

      expect(shown(), <String>['1', '2', '3']);
      expect(state().dataOrNull!.more, const AsyncState<bool>.data(false));
    });

    test('adds the next page once, also when asked twice', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));

      unawaited(notifier.loadMore());
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      expect(state().dataOrNull!.more.isLoading, isTrue);
      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.page, 1);

      await repository.requests.last.answer(pageOf(3, 4));
      expect(shown(), <String>['1', '2', '3', '4']);

      await notifier.loadMore();
      expect(repository.requests, hasLength(2), reason: 'that was the end');
    });

    test('shows a product once when it moved to the next page', () async {
      await repository.requests.single.answer(pageOf(1, 3, hasMore: true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      await repository.requests.last.answer(pageOf(3, 5));
      expect(shown(), <String>['1', '2', '3', '4', '5']);
    });

    test('a page that fails keeps the list and can be tried again', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      await repository.requests.last.answer(const Left(NetworkFailure()));

      expect(shown(), <String>['1', '2']);
      expect(
        state().dataOrNull!.more,
        const AsyncState<bool>.error(NetworkFailure()),
      );

      unawaited(notifier.loadMore());
      await pumpEventQueue();
      expect(repository.requests.last.page, 1);
      await repository.requests.last.answer(pageOf(3, 3));
      expect(shown(), <String>['1', '2', '3']);
    });

    test('a new filter starts again and drops the late answer', () async {
      container.read(catalogFilterProvider.notifier).search('  lamp ');
      await pumpEventQueue();
      expect(state().isLoading, isTrue);
      expect(
        repository.requests.last.filter,
        const ProductFilter(search: 'lamp'),
      );

      await repository.requests.last.answer(pageOf(7, 7));
      await repository.requests.first.answer(pageOf(1, 3));
      expect(shown(), <String>['7']);
    });

    test('a new filter drops a late next page', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      final PageRequest late = repository.requests.last;

      container.read(catalogFilterProvider.notifier).category('Audio');
      await pumpEventQueue();
      await repository.requests.last.answer(pageOf(7, 7));
      await late.answer(pageOf(3, 4));
      expect(shown(), <String>['7']);
    });

    test('refreshing keeps the list until the new one is there', () async {
      await repository.requests.single.answer(pageOf(1, 2));
      final Future<Failure?> refresh = notifier.refresh();
      await pumpEventQueue();
      expect(shown(), <String>['1', '2']);

      await repository.requests.last.answer(pageOf(5, 6));
      expect(await refresh, isNull);
      expect(shown(), <String>['5', '6']);
    });

    test('a refresh that fails keeps the list and says why', () async {
      await repository.requests.single.answer(pageOf(1, 2));
      final Future<Failure?> refresh = notifier.refresh();
      await repository.requests.last.answer(const Left(NetworkFailure()));
      expect(await refresh, isA<NetworkFailure>());
      expect(shown(), <String>['1', '2']);
    });

    test('a refresh replaces a next page that is on its way', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      final PageRequest late = repository.requests.last;

      unawaited(notifier.refresh());
      await pumpEventQueue();
      await late.answer(pageOf(3, 4));
      await repository.requests.last.answer(const Left(NetworkFailure()));

      expect(shown(), <String>['1', '2']);
      expect(state().dataOrNull!.more, const AsyncState<bool>.data(true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      expect(repository.requests.last.page, 1);
    });

    test('a next page waits for the running refresh', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
      unawaited(notifier.refresh());
      unawaited(notifier.loadMore());
      await pumpEventQueue();
      expect(repository.requests, hasLength(2));

      await repository.requests.last.answer(pageOf(5, 6, hasMore: true));
      await pumpEventQueue();
      expect(repository.requests, hasLength(3));
      expect(repository.requests.last.page, 1);
    });

    test('a first page that fails can be tried again', () async {
      await repository.requests.single.answer(const Left(ServerFailure()));
      expect(state(), const AsyncState<Catalog>.error(ServerFailure()));

      unawaited(notifier.refresh());
      await pumpEventQueue();
      expect(state().isLoading, isTrue);
      await repository.requests.last.answer(pageOf(1, 1));
      expect(shown(), <String>['1']);
    });

    test('a refresh after a new filter is not the old one', () async {
      await repository.requests.single.answer(pageOf(1, 1));
      unawaited(notifier.refresh());
      container.read(catalogFilterProvider.notifier).search('x');
      await pumpEventQueue();
      await repository.requests.last.answer(pageOf(7, 7));

      final int before = repository.requests.length;
      unawaited(notifier.refresh());
      await pumpEventQueue();
      expect(repository.requests, hasLength(before + 1));
    });

    test('the same search and category again changes nothing', () async {
      await repository.requests.single.answer(pageOf(1, 2));
      container.read(catalogFilterProvider.notifier)
        ..search(' ')
        ..category(null);
      await pumpEventQueue();
      expect(repository.requests, hasLength(1));
      expect(shown(), <String>['1', '2']);
    });

    test('a next page waits for the newest refresh', () async {
      await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
      unawaited(notifier.refresh());
      unawaited(notifier.loadMore());
      final PageRequest slow = repository.requests.last;

      container.read(catalogFilterProvider.notifier).search('x');
      await pumpEventQueue();
      await repository.requests.last.answer(pageOf(5, 6, hasMore: true));
      final Future<Failure?> refresh = notifier.refresh();
      final PageRequest newest = repository.requests.last;
      await slow.answer(pageOf(1, 2, hasMore: true));
      expect(repository.requests.last, same(newest));

      await newest.answer(pageOf(7, 8));
      await refresh;
      expect(shown(), <String>['7', '8']);
      final int before = repository.requests.length;
      unawaited(notifier.refresh());
      expect(repository.requests, hasLength(before + 1));
    });

    test('takes over what the product page found out', () async {
      await repository.requests.single.answer(pageOf(1, 3, hasMore: true));
      unawaited(notifier.loadMore());
      await pumpEventQueue();

      repository.onFetch = (String id) async => id == 'p-1'
          ? Right(productOf(1, available: 0))
          : const Left(NotFoundFailure());
      container
        ..listen(productNotifierProvider('p-1'), (_, _) {})
        ..listen(productNotifierProvider('p-2'), (_, _) {});
      await pumpEventQueue();
      expect(shown(), <String>['1', '3']);
      expect(state().dataOrNull!.products.first.isOutOfStock, isTrue);

      await repository.requests.last.answer(pageOf(4, 4));
      expect(shown(), <String>['1', '3', '4']);
      expect(state().dataOrNull!.products.first.isOutOfStock, isTrue);
    });
  });

  test('a next page that arrives after closing is dropped', () async {
    final ProviderSubscription<AsyncState<Catalog>> page = container.listen(
      catalogNotifierProvider,
      (_, _) {},
    );
    await pumpEventQueue();
    await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
    unawaited(container.read(catalogNotifierProvider.notifier).loadMore());
    await pumpEventQueue();
    expect(repository.requests.last.page, 1);

    page.close();
    await container.pump();
    await repository.requests.last.answer(pageOf(3, 4, hasMore: true));
    await pumpEventQueue();
    expect(repository.requests, hasLength(2));

    container.listen(catalogNotifierProvider, (_, _) {});
    expect(container.read(catalogNotifierProvider).isLoading, isTrue);
    await pumpEventQueue();
    expect(repository.requests.last.page, 0);
  });

  test('closing while the first page loads ends a waiting next page', () async {
    final ProviderSubscription<AsyncState<Catalog>> page = container.listen(
      catalogNotifierProvider,
      (_, _) {},
    );
    await pumpEventQueue();
    final Future<void> more = container
        .read(catalogNotifierProvider.notifier)
        .loadMore();
    page.close();
    await container.pump();
    await repository.requests.single.answer(pageOf(1, 2, hasMore: true));
    await more;
    expect(repository.requests, hasLength(1));
  });

  test('search and category are kept together', () {
    container.listen(catalogFilterProvider, (_, _) {});
    final CatalogFilter filter = container.read(catalogFilterProvider.notifier)
      ..search('lamp')
      ..category('Audio');
    expect(
      container.read(catalogFilterProvider),
      const ProductFilter(search: 'lamp', category: 'Audio'),
    );
    filter.category(null);
    expect(
      container.read(catalogFilterProvider),
      const ProductFilter(search: 'lamp'),
    );
  });

  test('categories stay when loading them again fails', () async {
    repository.onCategories = () async => const Right(<String>['Audio']);
    container.listen(categoriesNotifierProvider, (_, _) {});
    expect(container.read(categoriesNotifierProvider).isLoading, isTrue);
    await pumpEventQueue();
    repository.onCategories = () async => const Left(NetworkFailure());
    await container.read(categoriesNotifierProvider.notifier).reload();
    expect(container.read(categoriesNotifierProvider).dataOrNull, <String>[
      'Audio',
    ]);
  });

  test('categories that failed can be loaded again', () async {
    container.listen(categoriesNotifierProvider, (_, _) {});
    await pumpEventQueue();
    expect(
      container.read(categoriesNotifierProvider),
      const AsyncState<List<String>>.error(NetworkFailure()),
    );
    repository.onCategories = () async => const Right(<String>['Audio']);
    await container.read(categoriesNotifierProvider.notifier).reload();
    expect(container.read(categoriesNotifierProvider).dataOrNull, <String>[
      'Audio',
    ]);
  });

  group('ProductNotifier', () {
    AsyncState<ProductDetails> state() =>
        container.read(productNotifierProvider('p-1'));

    test('shows what the list knew, then the current product', () async {
      repository.remembered['p-1'] = productOf(1);
      repository.onFetch = (_) async => Right(productOf(1, available: 0));
      container.listen(productNotifierProvider('p-1'), (_, _) {});

      expect(state().dataOrNull!.product.isOutOfStock, isFalse);
      await pumpEventQueue();
      expect(state().dataOrNull!.product.isOutOfStock, isTrue);
      expect(state().dataOrNull!.outdated, isFalse);
    });

    test('says when the shown product may be out of date', () async {
      repository.remembered['p-1'] = productOf(1);
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      await pumpEventQueue();
      expect(state().dataOrNull!.product.name, 'Product 1');
      expect(state().dataOrNull!.outdated, isTrue);

      repository.onFetch = (_) async => Right(productOf(1));
      await container.read(productNotifierProvider('p-1').notifier).refresh();
      expect(state().dataOrNull!.outdated, isFalse);
    });

    test('a product that is gone is not shown any more', () async {
      repository.remembered['p-1'] = productOf(1);
      repository.onFetch = (_) async => const Left(NotFoundFailure());
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      await pumpEventQueue();
      expect(
        state(),
        const AsyncState<ProductDetails>.error(NotFoundFailure()),
      );
    });

    test('a product opened without the shop does not load the list', () async {
      repository.onFetch = (_) async => Right(productOf(1));
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      await pumpEventQueue();
      expect(state().dataOrNull!.product.name, 'Product 1');
      expect(repository.requests, isEmpty);
    });

    test('an unknown product loads, and can be tried again', () async {
      container.listen(productNotifierProvider('p-1'), (_, _) {});
      expect(state().isLoading, isTrue);
      await pumpEventQueue();
      expect(state(), const AsyncState<ProductDetails>.error(NetworkFailure()));

      repository.onFetch = (_) async => Right(productOf(1));
      final Future<void> retry = container
          .read(productNotifierProvider('p-1').notifier)
          .refresh();
      expect(state().isLoading, isTrue);
      await retry;
      expect(state().dataOrNull!.product.name, 'Product 1');
    });
  });
}
