// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_timeline_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$orderTimelineNotifierHash() =>
    r'715cf95210c9f160cb3a3f355bedce546f2be0c5';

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

abstract class _$OrderTimelineNotifier
    extends BuildlessAutoDisposeNotifier<AsyncState<List<OrderStep>>> {
  late final String id;

  AsyncState<List<OrderStep>> build(String id);
}

/// What happened to one order so far, oldest first (PRD story 31). Follows the
/// order: it loads again when that has moved on.
///
/// Copied from [OrderTimelineNotifier].
@ProviderFor(OrderTimelineNotifier)
const orderTimelineNotifierProvider = OrderTimelineNotifierFamily();

/// What happened to one order so far, oldest first (PRD story 31). Follows the
/// order: it loads again when that has moved on.
///
/// Copied from [OrderTimelineNotifier].
class OrderTimelineNotifierFamily extends Family<AsyncState<List<OrderStep>>> {
  /// What happened to one order so far, oldest first (PRD story 31). Follows the
  /// order: it loads again when that has moved on.
  ///
  /// Copied from [OrderTimelineNotifier].
  const OrderTimelineNotifierFamily();

  /// What happened to one order so far, oldest first (PRD story 31). Follows the
  /// order: it loads again when that has moved on.
  ///
  /// Copied from [OrderTimelineNotifier].
  OrderTimelineNotifierProvider call(String id) {
    return OrderTimelineNotifierProvider(id);
  }

  @override
  OrderTimelineNotifierProvider getProviderOverride(
    covariant OrderTimelineNotifierProvider provider,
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
  String? get name => r'orderTimelineNotifierProvider';
}

/// What happened to one order so far, oldest first (PRD story 31). Follows the
/// order: it loads again when that has moved on.
///
/// Copied from [OrderTimelineNotifier].
class OrderTimelineNotifierProvider
    extends
        AutoDisposeNotifierProviderImpl<
          OrderTimelineNotifier,
          AsyncState<List<OrderStep>>
        > {
  /// What happened to one order so far, oldest first (PRD story 31). Follows the
  /// order: it loads again when that has moved on.
  ///
  /// Copied from [OrderTimelineNotifier].
  OrderTimelineNotifierProvider(String id)
    : this._internal(
        () => OrderTimelineNotifier()..id = id,
        from: orderTimelineNotifierProvider,
        name: r'orderTimelineNotifierProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$orderTimelineNotifierHash,
        dependencies: OrderTimelineNotifierFamily._dependencies,
        allTransitiveDependencies:
            OrderTimelineNotifierFamily._allTransitiveDependencies,
        id: id,
      );

  OrderTimelineNotifierProvider._internal(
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
  AsyncState<List<OrderStep>> runNotifierBuild(
    covariant OrderTimelineNotifier notifier,
  ) {
    return notifier.build(id);
  }

  @override
  Override overrideWith(OrderTimelineNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: OrderTimelineNotifierProvider._internal(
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
    OrderTimelineNotifier,
    AsyncState<List<OrderStep>>
  >
  createElement() {
    return _OrderTimelineNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderTimelineNotifierProvider && other.id == id;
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
mixin OrderTimelineNotifierRef
    on AutoDisposeNotifierProviderRef<AsyncState<List<OrderStep>>> {
  /// The parameter `id` of this provider.
  String get id;
}

class _OrderTimelineNotifierProviderElement
    extends
        AutoDisposeNotifierProviderElement<
          OrderTimelineNotifier,
          AsyncState<List<OrderStep>>
        >
    with OrderTimelineNotifierRef {
  _OrderTimelineNotifierProviderElement(super.provider);

  @override
  String get id => (origin as OrderTimelineNotifierProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
