// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$orderRepositoryHash() => r'123bae3919b9677cdc746da0f56d37ca35bdb5c1';

/// The repository registered by `configureCore`; tests override it.
///
/// Copied from [orderRepository].
@ProviderFor(orderRepository)
final orderRepositoryProvider = Provider<OrderRepository>.internal(
  orderRepository,
  name: r'orderRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$orderRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OrderRepositoryRef = ProviderRef<OrderRepository>;
String _$orderFeedHash() => r'264071f70d6d4a8c29af6968222a540fedfc4260';

/// The live messages registered by `configureCore`; tests override them.
///
/// Copied from [orderFeed].
@ProviderFor(orderFeed)
final orderFeedProvider = Provider<OrderFeed>.internal(
  orderFeed,
  name: r'orderFeedProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$orderFeedHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OrderFeedRef = ProviderRef<OrderFeed>;
String _$unpaidOrderHash() => r'0457dddde23d3dfa6c4898e9ec3a70936df0017a';

/// The newest order that can still be paid, or `null`. Leads back to an order
/// whose page was left, or whose reply was lost.
///
/// Copied from [UnpaidOrder].
@ProviderFor(UnpaidOrder)
final unpaidOrderProvider =
    AutoDisposeNotifierProvider<UnpaidOrder, AsyncState<Order?>>.internal(
      UnpaidOrder.new,
      name: r'unpaidOrderProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$unpaidOrderHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$UnpaidOrder = AutoDisposeNotifier<AsyncState<Order?>>;
String _$orderNotifierHash() => r'587c38788fa38d0ce361af8d2d590469a8e043d2';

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

abstract class _$OrderNotifier
    extends BuildlessAutoDisposeNotifier<AsyncState<OrderView>> {
  late final String id;

  AsyncState<OrderView> build(String id);
}

/// One order (PRD stories 22 to 27). What it shows always comes from the
/// server: live messages and the end of the countdown only make it ask again.
///
/// Copied from [OrderNotifier].
@ProviderFor(OrderNotifier)
const orderNotifierProvider = OrderNotifierFamily();

/// One order (PRD stories 22 to 27). What it shows always comes from the
/// server: live messages and the end of the countdown only make it ask again.
///
/// Copied from [OrderNotifier].
class OrderNotifierFamily extends Family<AsyncState<OrderView>> {
  /// One order (PRD stories 22 to 27). What it shows always comes from the
  /// server: live messages and the end of the countdown only make it ask again.
  ///
  /// Copied from [OrderNotifier].
  const OrderNotifierFamily();

  /// One order (PRD stories 22 to 27). What it shows always comes from the
  /// server: live messages and the end of the countdown only make it ask again.
  ///
  /// Copied from [OrderNotifier].
  OrderNotifierProvider call(String id) {
    return OrderNotifierProvider(id);
  }

  @override
  OrderNotifierProvider getProviderOverride(
    covariant OrderNotifierProvider provider,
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
  String? get name => r'orderNotifierProvider';
}

/// One order (PRD stories 22 to 27). What it shows always comes from the
/// server: live messages and the end of the countdown only make it ask again.
///
/// Copied from [OrderNotifier].
class OrderNotifierProvider
    extends
        AutoDisposeNotifierProviderImpl<OrderNotifier, AsyncState<OrderView>> {
  /// One order (PRD stories 22 to 27). What it shows always comes from the
  /// server: live messages and the end of the countdown only make it ask again.
  ///
  /// Copied from [OrderNotifier].
  OrderNotifierProvider(String id)
    : this._internal(
        () => OrderNotifier()..id = id,
        from: orderNotifierProvider,
        name: r'orderNotifierProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$orderNotifierHash,
        dependencies: OrderNotifierFamily._dependencies,
        allTransitiveDependencies:
            OrderNotifierFamily._allTransitiveDependencies,
        id: id,
      );

  OrderNotifierProvider._internal(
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
  AsyncState<OrderView> runNotifierBuild(covariant OrderNotifier notifier) {
    return notifier.build(id);
  }

  @override
  Override overrideWith(OrderNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: OrderNotifierProvider._internal(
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
  AutoDisposeNotifierProviderElement<OrderNotifier, AsyncState<OrderView>>
  createElement() {
    return _OrderNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderNotifierProvider && other.id == id;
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
mixin OrderNotifierRef
    on AutoDisposeNotifierProviderRef<AsyncState<OrderView>> {
  /// The parameter `id` of this provider.
  String get id;
}

class _OrderNotifierProviderElement
    extends
        AutoDisposeNotifierProviderElement<OrderNotifier, AsyncState<OrderView>>
    with OrderNotifierRef {
  _OrderNotifierProviderElement(super.provider);

  @override
  String get id => (origin as OrderNotifierProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
