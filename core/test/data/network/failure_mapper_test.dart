import 'package:core/data/network/failure_mapper.dart';
import 'package:core/domain/failures.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

Failure _map(int status, {Object? body, Map<String, List<String>>? headers}) {
  final RequestOptions request = RequestOptions(path: '/x');
  return mapDioError(
    DioException.badResponse(
      statusCode: status,
      requestOptions: request,
      response: Response<Object?>(
        requestOptions: request,
        statusCode: status,
        data: body,
        headers: Headers.fromMap(headers ?? const {}),
      ),
    ),
  );
}

void main() {
  test('a conflict carries the reason from the server', () {
    final Failure f = _map(409, body: {'message': 'Order is already paid'});
    expect(f, isA<ConflictFailure>());
    expect(f.userMessage, 'Order is already paid');
  });

  test('a conflict without a reason says nothing about usernames', () {
    final Failure f = _map(409);
    expect(f, isA<ConflictFailure>());
    expect(f.userMessage, StringsError.conflict);
  });

  test('a refused form keeps the reason from the server', () {
    final Failure f = _map(400, body: {'message': 'must not be blank'});
    expect((f as ValidationFailure).serverMessage, 'must not be blank');
  });

  test('too many attempts waits as long as the server says', () {
    final Failure f = _map(
      429,
      headers: {
        'retry-after': ['17'],
      },
    );
    expect((f as RateLimitedFailure).retryAfter, const Duration(seconds: 17));
  });

  test('too many attempts waits 60 seconds when the server says nothing', () {
    expect(
      (_map(429) as RateLimitedFailure).retryAfter,
      const Duration(seconds: 60),
    );
  });

  test('401, 403, 500 and a lost connection each have their own failure', () {
    expect(_map(401), isA<AuthenticationFailure>());
    expect(_map(403), isA<AuthorizationFailure>());
    expect(_map(500), isA<ServerFailure>());
    expect(
      mapDioError(
        DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'down',
        ),
      ),
      isA<NetworkFailure>(),
    );
  });
}
