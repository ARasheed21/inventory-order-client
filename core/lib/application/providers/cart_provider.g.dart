// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$cartRepositoryHash() => r'32265585a701447810c5cd8a66079dcace9ad1d0';

/// The repository registered by `configureCore`; tests override it.
///
/// Copied from [cartRepository].
@ProviderFor(cartRepository)
final cartRepositoryProvider = Provider<CartRepository>.internal(
  cartRepository,
  name: r'cartRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$cartRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CartRepositoryRef = ProviderRef<CartRepository>;
String _$cartNotifierHash() => r'a4c3047a3c7abfaf0a2d4e367e08b554ceeb41b1';

/// The cart of the logged-in customer (PRD stories 15 to 20).
///
/// Changed quantities show at once. For that the notifier keeps two things:
/// what the server last confirmed, and what the customer wants instead. The
/// state is both combined, so going back means forgetting the wish.
///
/// Requests run one after the other, so that an answer always describes the
/// cart after every request before it.
///
/// Copied from [CartNotifier].
@ProviderFor(CartNotifier)
final cartNotifierProvider =
    NotifierProvider<CartNotifier, AsyncState<Cart>>.internal(
      CartNotifier.new,
      name: r'cartNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$cartNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CartNotifier = Notifier<AsyncState<Cart>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
