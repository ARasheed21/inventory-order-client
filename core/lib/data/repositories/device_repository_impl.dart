import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/failures.dart';
import '../../domain/repositories/device_repository.dart';
import '../network/failure_mapper.dart';
import '../network/generated/src/api/push_messages_api.dart';
import '../network/generated/src/model/register_device_request.dart';
import '../network/generated/src/serializers.dart';

/// Data-layer implementation backed by the generated contract client.
final class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl({required Dio dio})
    : _api = PushMessagesApi(dio, standardSerializers);

  final PushMessagesApi _api;

  @override
  Future<Either<Failure, void>> register(String address) async {
    try {
      await _api.registerDevice(
        registerDeviceRequest: RegisterDeviceRequest(
          (RegisterDeviceRequestBuilder b) => b..installationId = address,
        ),
      );
      return const Right(null);
    } on DioException catch (e, s) {
      return Left(mapDioError(e, stackTrace: s));
    }
  }
}
