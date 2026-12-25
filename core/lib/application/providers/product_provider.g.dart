// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$productNotifierHash() => r'838089d6d0a4788e7a5910956512c55f4f411cbe';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$ProductNotifier
    extends BuildlessAutoDisposeNotifier<AsyncState<ProductDetails>> {
  late final String id;

  AsyncState<ProductDetails> build(String id);
}

/// One product. Starts with what the list already knows about it, and loads
/// the current state right away.
///
/// Copied from [ProductNotifier].
@ProviderFor(ProductNotifier)
const productNotifierProvider = ProductNotifierFamily();

/// One product. Starts with what the list already knows about it, and loads
/// the current state right away.
///
/// Copied from [ProductNotifier].
class ProductNotifierFamily extends Family<AsyncState<ProductDetails>> {
  /// One product. Starts with what the list already knows about it, and loads
  /// the current state right away.
  ///
  /// Copied from [ProductNotifier].
  const ProductNotifierFamily();

  /// One product. Starts with what the list already knows about it, and loads
  /// the current state right away.
  ///
  /// Copied from [ProductNotifier].
  ProductNotifierProvider call(String id) {
    return ProductNotifierProvider(id);
  }

  @override
  ProductNotifierProvider getProviderOverride(
    covariant ProductNotifierProvider provider,
  ) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'productNotifierProvider';
}

/// One product. Starts with what the list already knows about it, and loads
/// the current state right away.
///
/// Copied from [ProductNotifier].
class ProductNotifierProvider
    extends
        AutoDisposeNotifierProviderImpl<
          ProductNotifier,
          AsyncState<ProductDetails>
        > {
  /// One product. Starts with what the list already knows about it, and loads
  /// the current state right away.
  ///
  /// Copied from [ProductNotifier].
  ProductNotifierProvider(String id)
    : this._internal(
        () => ProductNotifier()..id = id,
        from: productNotifierProvider,
        name: r'productNotifierProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$productNotifierHash,
        dependencies: ProductNotifierFamily._dependencies,
        allTransitiveDependencies:
            ProductNotifierFamily._allTransitiveDependencies,
        id: id,
      );

  ProductNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  AsyncState<ProductDetails> runNotifierBuild(
    covariant ProductNotifier notifier,
  ) {
    return notifier.build(id);
  }

  @override
  Override overrideWith(ProductNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: ProductNotifierProvider._internal(
        () => create()..id = id,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<
    ProductNotifier,
    AsyncState<ProductDetails>
  >
  createElement() {
    return _ProductNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductNotifierProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ProductNotifierRef
    on AutoDisposeNotifierProviderRef<AsyncState<ProductDetails>> {
  /// The parameter `id` of this provider.
  String get id;
}

class _ProductNotifierProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          ProductNotifier,
          AsyncState<ProductDetails>
        >
    with ProductNotifierRef {
  _ProductNotifierProviderElement(super.provider);

  @override
  String get id => (origin as ProductNotifierProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
