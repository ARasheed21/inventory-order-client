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
String _$catalogFilterHash() => r'c421632f3df81c6f93e9a9ee052b3548ac5a522a';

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
String _$catalogNotifierHash() => r'a34b3d69a2716ac886f12c9456794eddf9eab924';

/// The product list for the current [CatalogFilter], page by page. Until the
/// server answers it shows the products on the phone.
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
    r'a2c3ffe4fcb193aff2a98813a729fd14f11c8106';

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
