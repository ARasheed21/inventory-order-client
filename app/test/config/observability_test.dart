import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/certificate_pinning.dart';
import 'package:inventory_app/config/observability.dart';

void main() {
  test('a failed save names the database error, not the saved values', () {
    final String? text = describeError(
      SqliteException(
        13,
        'database or disk is full',
        null,
        'INSERT INTO saved_orders VALUES (?)',
        <Object?>['{"street":"12 Nile Street"}'],
      ),
    );
    expect(text, 'SqliteException(13)');
  });

  test('a refused server is named', () {
    expect(
      describeError(const CertificatePinException('api.example.com', 'abc')),
      contains('api.example.com'),
    );
  });

  test('a request is described without its address and content', () {
    final String? text = describeError(
      DioException.badResponse(
        statusCode: 500,
        requestOptions: RequestOptions(path: '/orders/secret-id'),
        response: Response<Object?>(
          requestOptions: RequestOptions(),
          statusCode: 500,
          data: '12 Nile Street',
        ),
      ),
    );
    expect(text, 'DioException badResponse 500');
  });

  test('secure storage gives its code only', () {
    expect(
      describeError(PlatformException(code: 'Read', message: 'secret')),
      'PlatformException Read',
    );
  });

  test('a live message that nobody understands says why', () {
    expect(
      describeError(const UnknownFailure(message: 'Ignored malformed (x).')),
      'Ignored malformed (x).',
    );
  });

  test('nothing is said about other errors', () {
    expect(describeError(const FormatException('secret')), isNull);
  });
}
