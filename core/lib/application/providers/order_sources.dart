import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/repositories/order_feed.dart';
import '../../domain/repositories/order_repository.dart';
import '../injection.dart';

part 'order_sources.g.dart';

/// The repository registered by `configureCore`; tests override it.
@Riverpod(keepAlive: true)
OrderRepository orderRepository(Ref ref) => getIt<OrderRepository>();

/// The live messages registered by `configureCore`; tests override them.
@Riverpod(keepAlive: true)
OrderFeed orderFeed(Ref ref) => getIt<OrderFeed>();
