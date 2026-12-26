import 'package:fpdart/fpdart.dart';

import '../failures.dart';

/// Where the server sends messages about orders to. A logout ends them.
abstract interface class DeviceRepository {
  /// Messages for whoever is logged in go to [address] from now on. Doing it
  /// again changes nothing.
  Future<Either<Failure, void>> register(String address);
}
