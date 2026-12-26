// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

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
String _$orderListNotifierHash() => r'b3cccf09a6d950c04aa493efe0744399ac4879b4';

/// The customer's orders, page by page (PRD stories 28 to 30). Until the server
/// answers it shows the orders on the phone. Live messages only make it ask
/// the server again.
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
