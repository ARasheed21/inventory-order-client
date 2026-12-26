import 'package:core/data/repositories/device_repository_impl.dart';
import 'package:core/domain/failures.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

import '../../support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  late DeviceRepositoryImpl devices;

  setUp(() {
    backend = FakeBackend();
    devices = DeviceRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
        ..httpClientAdapter = backend,
    );
  });

  test('tells the server where messages go', () async {
    backend.on('PUT /api/devices/current', (_) => const Reply(204));
    expect((await devices.register('phone')).isRight(), isTrue);
    expect(backend.requests.single.body, <String, Object?>{
      'installationId': 'phone',
    });
  });

  test('says when the server was not reached', () async {
    backend.on('PUT /api/devices/current', (_) => offline());
    expect(
      (await devices.register('phone')).getLeft().toNullable(),
      isA<NetworkFailure>(),
    );
  });
}
