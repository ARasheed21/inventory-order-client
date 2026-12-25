import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart' hide Order;

import '../../domain/entities/address.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/resource_key.dart';
import '../cache/read_cache.dart';
import '../network/generated/src/api/cart_api.dart';
import '../network/generated/src/api/orders_api.dart';
import '../network/generated/src/model/checkout_request.dart';
import '../network/generated/src/model/order_item_response.dart';
import '../network/generated/src/model/order_list_response.dart';
import '../network/generated/src/model/order_response.dart';
import '../network/generated/src/model/shipping_address.dart';
import '../network/generated/src/serializers.dart';
import '../network/failure_mapper.dart';

/// Data-layer implementation backed by the generated contract client and
/// the in-memory cache (FR-011): reads serve cached data on failure, marked
/// stale; pushes invalidate + refresh (FR-007).
final class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({required Dio dio, required ReadCache cache})
    : _api = OrdersApi(dio, standardSerializers),
      _cart = CartApi(dio, standardSerializers),
      _cache = cache;

  final OrdersApi _api;
  final CartApi _cart;
  final ReadCache _cache;

  @override
  Future<Either<Failure, List<OrderSummary>>> listOrders() async {
    try {
      final Response<OrderListResponse> response = await _api.listOrders();
      final List<OrderSummary> orders =
          response.data?.content
              ?.map(
                (OrderResponse o) => OrderSummary(
                  id: o.id ?? '',
                  status: o.status ?? '',
                  total: (o.totalAmount ?? 0).toDouble(),
                ),
              )
              .toList() ??
          <OrderSummary>[];
      _cache.put<List<OrderSummary>>(OrderRepository.listKey, orders);
      return Right(orders);
    } on DioException catch (e, s) {
      if (e.response?.statusCode == 404) {
        // New account has no orders — backend 404 should be empty, not error.
        const List<OrderSummary> empty = <OrderSummary>[];
        _cache.put<List<OrderSummary>>(OrderRepository.listKey, empty);
        return const Right(empty);
      }
      final Failure failure = mapDioError(e, stackTrace: s);
      // Offline fallback: stale cached content with a friendly failure.
      final List<OrderSummary>? cached = _cache.get<List<OrderSummary>>(
        OrderRepository.listKey,
      );
      if (cached != null) {
        _cache.markStale(OrderRepository.listKey);
        return Right(cached);
      }
      return Left(failure);
    }
  }

  @override
  Future<Either<Failure, Order>> checkOut(Address address) => _one(
    () => _cart.checkOut(
      checkoutRequest: CheckoutRequest(
        (CheckoutRequestBuilder b) => b.shippingAddress
          ..street = address.street
          ..city = address.city
          ..state = address.state
          ..postalCode = address.postalCode
          ..country = address.country,
      ),
    ),
  );

  @override
  Future<Either<Failure, Order>> fetch(String id) =>
      _one(() => _api.getOrder(id: id));

  @override
  Future<Either<Failure, Order>> pay(String id) =>
      _one(() => _api.processPayment(id: id));

  @override
  Future<Either<Failure, Order>> cancel(String id) =>
      _one(() => _api.cancelOrder(id: id));

  @override
  Future<Either<Failure, Order?>> newestUnpaid() async {
    try {
      final OrderResponse? newest = (await _api.listOrders(
        status: 'PENDING',
        page: 0,
        size: 1,
      )).data?.content?.firstOrNull;
      return Right(newest == null ? null : _remember(newest));
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Order? known(String id) => _cache.get<Order>(_key(id));

  Future<Either<Failure, Order>> _one(
    Future<Response<OrderResponse>> Function() send,
  ) async {
    try {
      final OrderResponse? body = (await send()).data;
      final Order? order = body == null ? null : _remember(body);
      return order == null ? const Left(ServerFailure()) : Right(order);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  Order? _remember(OrderResponse response) {
    final Order? order = _toDomain(response);
    if (order != null) _cache.put<Order>(_key(order.id), order);
    return order;
  }

  static ResourceKey _key(String id) => ResourceKey('order', id);

  /// `null` for an order without an id, which could not be opened or paid.
  static Order? _toDomain(OrderResponse r) {
    final String id = r.id ?? '';
    if (id.isEmpty) return null;
    final String currency = r.currency ?? '';
    Money? money(num? amount) =>
        amount == null ? null : Money.fromNumber(amount, currency);
    final ShippingAddress? address = r.shippingAddress;
    return Order(
      id: id,
      status: OrderStatus.fromWire(r.status),
      lines: <OrderLine>[
        for (final OrderItemResponse item in r.items ?? <OrderItemResponse>[])
          OrderLine(
            productId: item.productId ?? '',
            name: item.productName ?? item.productId ?? '',
            quantity: item.quantity ?? 0,
            unitPrice: money(item.unitPrice),
          ),
      ],
      total: money(r.totalAmount),
      address: address == null
          ? null
          : Address(
              street: address.street,
              city: address.city,
              state: address.state,
              postalCode: address.postalCode,
              country: address.country,
            ),
      secondsToPay: r.reservationSecondsRemaining ?? 0,
    );
  }
}
