// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$orderListNotifierHash() => r'a77d80b4dfd42b39a52e85ad92cb878cf1dca1b9';

/// The customer's orders, page by page (PRD stories 28 to 30). What it shows
/// always comes from the server: live messages only make it ask again.
///
/// Copied from [OrderListNotifier].
@ProviderFor(OrderListNotifier)
final orderListNotifierProvider =
    AutoDisposeNotifierProvider<
      OrderListNotifier,
      AsyncState<OrderList>
    >.internal(
      OrderListNotifier.new,
      name: r'orderListNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$orderListNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$OrderListNotifier = AutoDisposeNotifier<AsyncState<OrderList>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
