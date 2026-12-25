import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/cart.dart';
import '../../domain/failures.dart';
import '../../domain/repositories/cart_repository.dart';
import '../network/failure_mapper.dart';
import '../network/generated/src/api/cart_api.dart';
import '../network/generated/src/model/cart_item_request.dart';
import '../network/generated/src/model/cart_response.dart';
import '../network/generated/src/model/update_cart_item_request.dart';
import '../network/generated/src/serializers.dart';

/// Data-layer implementation backed by the generated contract client.
final class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required Dio dio})
    : _api = CartApi(dio, standardSerializers);

  final CartApi _api;

  @override
  Future<Either<Failure, List<CartItem>>> items() async {
    try {
      return Right(<CartItem>[
        for (final CartResponse r
            in (await _api.getCart()).data ?? <CartResponse>[])
          if (_toDomain(r) case final CartItem item) item,
      ]);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }

  @override
  Future<Either<Failure, CartItem>> add(String productId, int quantity) =>
      _change(
        () => _api.addCartItem(
          cartItemRequest: CartItemRequest(
            (CartItemRequestBuilder b) => b
              ..productId = productId
              ..quantity = quantity,
          ),
        ),
      );

  @override
  Future<Either<Failure, CartItem>> setQuantity(String itemId, int quantity) =>
      _change(
        () => _api.updateCartItem(
          itemId: itemId,
          updateCartItemRequest: UpdateCartItemRequest(
            (UpdateCartItemRequestBuilder b) => b..quantity = quantity,
          ),
        ),
      );

  @override
  Future<Either<Failure, void>> remove(String itemId) async {
    try {
      await _api.deleteCartItem(itemId: itemId);
      return const Right(null);
    } on DioException catch (e, s) {
      return Left(_changeFailure(e, s));
    }
  }

  Future<Either<Failure, CartItem>> _change(
    Future<Response<CartResponse>> Function() send,
  ) async {
    try {
      final CartResponse? body = (await send()).data;
      final CartItem? item = body == null ? null : _toDomain(body);
      return item == null ? const Left(ServerFailure()) : Right(item);
    } on DioException catch (e, s) {
      return Left(_changeFailure(e, s));
    }
  }

  /// The app never sends a quantity below 1, so a request that the server
  /// calls invalid names a product or an item that is gone.
  static Failure _changeFailure(DioException e, StackTrace s) =>
      switch (mapDioError(e, stackTrace: s)) {
        ValidationFailure() => const NotFoundFailure(),
        final Failure failure => failure,
      };

  /// `null` for an item without the ids needed to show and change it.
  static CartItem? _toDomain(CartResponse r) {
    final String id = r.id ?? '';
    final String productId = r.productId ?? '';
    if (id.isEmpty || productId.isEmpty) return null;
    return CartItem(id: id, productId: productId, quantity: r.quantity ?? 1);
  }
}
