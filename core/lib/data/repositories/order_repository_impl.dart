import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart' hide Order;

import '../../domain/entities/address.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/payment_session.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/resource_key.dart';
import '../cache/read_cache.dart';
import '../cache/saved_data.dart';
import '../network/generated/src/api/cart_api.dart';
import '../network/generated/src/api/orders_api.dart';
import '../network/generated/src/api/payments_api.dart';
import '../network/generated/src/model/checkout_request.dart';
import '../network/generated/src/model/order_item_response.dart';
import '../network/generated/src/model/order_list_response.dart';
import '../network/generated/src/model/order_response.dart';
import '../network/generated/src/model/order_timeline_entry.dart';
import '../network/generated/src/model/payment_session_response.dart';
import '../network/generated/src/model/shipping_address.dart';
import '../network/generated/src/serializers.dart';
import '../network/failure_mapper.dart';

/// Data-layer implementation backed by the generated contract client. Every
/// order it loads is kept in the [ReadCache] and in [SavedData] until the login
/// ends.
final class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl({
    required Dio dio,
    required ReadCache cache,
    required SavedData saved,
  }) : _api = OrdersApi(dio, standardSerializers),
       _cart = CartApi(dio, standardSerializers),
       _payments = PaymentsApi(dio, standardSerializers),
       _cache = cache,
       _saved = saved;

  final OrdersApi _api;
  final CartApi _cart;
  final PaymentsApi _payments;
  final ReadCache _cache;
  final SavedData _saved;

  @override
  Future<Either<Failure, OrderPage>> list({int page = 0}) async {
    try {
      final OrderListResponse? body = (await _api.listOrders(
        page: page,
        size: OrderRepository.pageSize,
      )).data;
      final Iterable<OrderResponse> content =
          body?.content ?? const <OrderResponse>[];
      final List<Order> orders = List<Order>.unmodifiable(
        content.map(_toDomain).nonNulls,
      );
      _remember(orders);
      return Right(
        OrderPage(
          orders: orders,
          hasMore:
              content.isNotEmpty &&
              (page + 1) * OrderRepository.pageSize < (body?.total ?? 0),
        ),
      );
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Future<List<Order>> saved() async {
    final List<Order> all = <Order>[
      for (final Order o in await _saved.orders()) known(o.id) ?? o,
    ];
    all.forEach(_cacheOne);
    return all;
  }

  @override
  Future<Either<Failure, List<OrderStep>>> timeline(String id) async {
    try {
      final BuiltList<OrderTimelineEntry>? body = (await _api.getOrderTimeline(
        id: id,
      )).data;
      return Right(<OrderStep>[
        for (final OrderTimelineEntry entry in body ?? <OrderTimelineEntry>[])
          OrderStep(status: OrderStatus.fromWire(entry.status), at: entry.at),
      ]);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Future<Either<Failure, Order>> checkOut(Address address) => _one(
    () => _cart.checkOut(
      checkoutRequest: CheckoutRequest(
        (CheckoutRequestBuilder b) => b.shippingAddress
          ..recipientName = address.recipientName
          ..phone = address.phone
          ..street = address.street
          ..city = address.city
          ..state = address.state
          ..postalCode = address.postalCode
          ..country = address.country,
      ),
    ),
  );

  @override
  Future<Either<Failure, Order>> fetch(String id) async {
    final Either<Failure, Order> result = await _one(
      () => _api.getOrder(id: id),
    );
    if (result.getLeft().toNullable() is NotFoundFailure) {
      _cache.invalidate(_key(id));
      unawaited(_saved.forgetOrder(id));
    }
    return result;
  }

  @override
  Future<Either<Failure, PaymentSession>> startPayment(String id) async {
    try {
      final PaymentSessionResponse? body = (await _payments.startPayment(
        id: id,
      )).data;
      return switch (body?.provider) {
        null => const Left(ServerFailure()),
        PaymentSessionResponseProviderEnum.SIMULATED => const Right(
          SimulatedPayment(),
        ),
        _ => Right(
          SheetPayment(
            publicKey: body!.publicKey,
            clientSecret: body.clientSecret,
          ),
        ),
      };
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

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
      )).data?.content.firstOrNull;
      return Right(newest == null ? null : _rememberOne(newest));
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
      final Order? order = body == null ? null : _rememberOne(body);
      return order == null ? const Left(ServerFailure()) : Right(order);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  Order? _rememberOne(OrderResponse response) {
    final Order? order = _toDomain(response);
    if (order != null) _remember(<Order>[order]);
    return order;
  }

  void _remember(List<Order> orders) {
    orders.forEach(_cacheOne);
    // The answer does not wait for the phone.
    unawaited(_saved.saveOrders(orders));
  }

  void _cacheOne(Order order) => _cache.put<Order>(_key(order.id), order);

  static ResourceKey _key(String id) => ResourceKey('order', id);

  /// `null` for an order without an id, which could not be opened or paid.
  static Order? _toDomain(OrderResponse r) {
    if (r.id.isEmpty) return null;
    Money? money(num amount) => Money.fromNumber(amount, r.currency);
    final ShippingAddress address = r.shippingAddress;
    return Order(
      id: r.id,
      status: OrderStatus.fromWire(r.status),
      lines: <OrderLine>[
        for (final OrderItemResponse item in r.items)
          OrderLine(
            productId: item.productId,
            name: item.productName,
            quantity: item.quantity,
            unitPrice: money(item.unitPrice),
          ),
      ],
      total: money(r.totalAmount),
      address: Address(
        recipientName: address.recipientName,
        phone: address.phone,
        street: address.street,
        city: address.city,
        state: address.state,
        postalCode: address.postalCode,
        country: address.country,
      ),
      secondsToPay: r.reservationSecondsRemaining,
      placedAt: r.createdAt,
    );
  }
}
