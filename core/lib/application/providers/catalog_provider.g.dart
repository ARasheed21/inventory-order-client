// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$productRepositoryHash() => r'676ab017727a51d02e9606085b18372040fb753a';

/// The repository registered by `configureCore`; tests override it.
///
/// Copied from [productRepository].
@ProviderFor(productRepository)
final productRepositoryProvider = Provider<ProductRepository>.internal(
  productRepository,
  name: r'productRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$productRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ProductRepositoryRef = ProviderRef<ProductRepository>;
String _$catalogFilterHash() => r'54158108bc794830ab1bc364ad44b6fee9920d8e';

/// What the customer searches for in the shop. Changing it starts the
/// product list again.
///
/// Copied from [CatalogFilter].
@ProviderFor(CatalogFilter)
final catalogFilterProvider =
    AutoDisposeNotifierProvider<CatalogFilter, ProductFilter>.internal(
      CatalogFilter.new,
      name: r'catalogFilterProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$catalogFilterHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CatalogFilter = AutoDisposeNotifier<ProductFilter>;
String _$catalogNotifierHash() => r'54dcbccb8bac6240cf8797ed365b79f8c9e83ded';

/// The product list for the current [CatalogFilter], page by page.
///
/// Copied from [CatalogNotifier].
@ProviderFor(CatalogNotifier)
final catalogNotifierProvider =
    AutoDisposeNotifierProvider<CatalogNotifier, AsyncState<Catalog>>.internal(
      CatalogNotifier.new,
      name: r'catalogNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$catalogNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CatalogNotifier = AutoDisposeNotifier<AsyncState<Catalog>>;
String _$categoriesNotifierHash() =>
    r'145ecd9e08395c5bfa3a87977bc6a0c46ae2f722';

/// The categories a customer can choose from.
///
/// Copied from [CategoriesNotifier].
@ProviderFor(CategoriesNotifier)
final categoriesNotifierProvider =
    AutoDisposeNotifierProvider<
      CategoriesNotifier,
      AsyncState<List<String>>
    >.internal(
      CategoriesNotifier.new,
      name: r'categoriesNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$categoriesNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CategoriesNotifier = AutoDisposeNotifier<AsyncState<List<String>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
