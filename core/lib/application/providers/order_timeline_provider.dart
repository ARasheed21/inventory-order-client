import 'dart:async';

import 'package:fpdart/fpdart.dart' hide Order;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/order.dart';
import '../../domain/failures.dart';
import '../async_state.dart';
import 'auth_provider.dart';
import 'order_provider.dart';
import 'order_sources.dart';

part 'order_timeline_provider.g.dart';

/// What happened to one order so far, oldest first (PRD story 31). Follows the
/// order: it loads again when that has moved on.
@riverpod
class OrderTimelineNotifier extends _$OrderTimelineNotifier {
  /// The running load; only its answer counts. `null` when nobody is logged
  /// in or the page is closed.
  Object? _running;

  @override
  AsyncState<List<OrderStep>> build(String id) {
    final String? user = ref.watch(currentUserProvider);
    ref.onDispose(() => _running = null);
    if (user == null) {
      _running = null;
      return const AsyncState<List<OrderStep>>.loading();
    }
    ref.listen(
      orderNotifierProvider(id).select(
        (AsyncState<OrderView> order) => (
          order.dataOrNull?.order.status,
          order.dataOrNull?.outdated ?? true,
        ),
      ),
      (_, (OrderStatus?, bool) order) {
        final (OrderStatus? status, bool outdated) = order;
        if (status != null && !outdated && !_reaches(status)) {
          unawaited(refresh());
        }
      },
    );
    final Object first = _running = Object();
    scheduleMicrotask(() {
      if (identical(_running, first)) unawaited(refresh());
    });
    return const AsyncState<List<OrderStep>>.loading();
  }

  /// Loads the timeline again. The steps on screen stay until the answer
  /// arrives, and after a failure only if they still fit the order.
  Future<void> refresh() async {
    if (_running == null) return;
    final Object load = _running = Object();
    if (state.dataOrNull == null) {
      state = const AsyncState<List<OrderStep>>.loading();
    }
    final Either<Failure, List<OrderStep>> result = await ref
        .read(orderRepositoryProvider)
        .timeline(id);
    if (!identical(_running, load)) return;
    result.fold((Failure failure) {
      final OrderStatus? status = ref
          .read(orderNotifierProvider(id))
          .dataOrNull
          ?.order
          .status;
      if (status == null || !_reaches(status)) {
        state = AsyncState<List<OrderStep>>.error(failure);
      }
    }, (List<OrderStep> steps) => state = AsyncState.data(steps));
  }

  bool _reaches(OrderStatus status) =>
      state.dataOrNull?.lastOrNull?.status == status;
}
