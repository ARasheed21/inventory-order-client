import 'package:core/data/repositories/cart_repository_impl.dart';
import 'package:core/domain/entities/cart.dart';
import 'package:core/domain/failures.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:test/test.dart';

import '../../support/fake_backend.dart';

Map<String, Object?> _item(int quantity) => <String, Object?>{
  'id': 'i-1',
  'customerId': 'alice',
  'productId': 'p-1',
  'quantity': quantity,
};

T _right<T>(Either<Failure, T> result) =>
    result.getOrElse((Failure f) => fail('expected an answer, got $f'));

void main() {
  late FakeBackend backend;
  late CartRepositoryImpl cart;

  setUp(() {
    backend = FakeBackend();
    cart = CartRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
        ..httpClientAdapter = backend,
    );
  });

  void expectItem(CartItem item, {required int quantity}) {
    expect(item.id, 'i-1');
    expect(item.productId, 'p-1');
    expect(item.quantity, quantity);
  }

  test('reads the cart, without items that could not be changed', () async {
    backend.on(
      'GET /api/cart',
      (_) => Reply(200, <Object?>[
        _item(2),
        <String, Object?>{'productId': 'p-2', 'quantity': 1},
      ]),
    );
    expectItem(_right(await cart.items()).single, quantity: 2);
  });

  test('an empty cart is not a failure', () async {
    backend.on('GET /api/cart', (_) => const Reply(200, <Object?>[]));
    expect(_right(await cart.items()), isEmpty);
  });

  test('adds units and reads the new quantity', () async {
    backend.on('POST /api/cart', (_) => Reply(200, _item(5)));
    expectItem(_right(await cart.add('p-1', 3)), quantity: 5);
    expect(backend.requests.single.body, <String, Object?>{
      'productId': 'p-1',
      'quantity': 3,
    });
  });

  test('changes a quantity and leaves the product alone', () async {
    backend.on('PUT /api/cart/i-1', (_) => Reply(200, _item(4)));
    expectItem(_right(await cart.setQuantity('i-1', 4)), quantity: 4);
    expect(backend.requests.single.body, <String, Object?>{'quantity': 4});
  });

  test('removes an item', () async {
    backend.on('DELETE /api/cart/i-1', (_) => const Reply(204));
    expect((await cart.remove('i-1')).isRight(), isTrue);
  });

  test('an item or product that is gone is not found', () async {
    // The contract names 400 for an unknown product and 404 for the item.
    for (final int status in <int>[400, 404]) {
      Reply refuse(_) => apiError(status, 'gone');
      backend
        ..on('POST /api/cart', refuse)
        ..on('PUT /api/cart/i-1', refuse)
        ..on('DELETE /api/cart/i-1', refuse);
      for (final Either<Failure, Object?> result in <Either<Failure, Object?>>[
        await cart.add('p-1', 1),
        await cart.setQuantity('i-1', 2),
        await cart.remove('i-1'),
      ]) {
        expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
      }
    }
  });

  test('other failures keep their meaning', () async {
    backend
      ..on('GET /api/cart', (_) => offline())
      ..on('POST /api/cart', (_) => apiError(500, 'oops'));
    expect((await cart.items()).getLeft().toNullable(), isA<NetworkFailure>());
    expect(
      (await cart.add('p-1', 1)).getLeft().toNullable(),
      isA<ServerFailure>(),
    );
  });

  test('an answer without an item is a failure of the server', () async {
    backend.on('POST /api/cart', (_) => const Reply(200, <String, Object?>{}));
    expect(
      (await cart.add('p-1', 1)).getLeft().toNullable(),
      isA<ServerFailure>(),
    );
  });
}
