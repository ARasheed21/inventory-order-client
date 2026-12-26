import 'dart:async';

import 'package:core/core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:inventory_app/config/push.dart';

/// A server that remembers where messages go.
final class FakeDeviceRepository implements DeviceRepository {
  /// Every address that was sent, also the refused ones.
  final List<String> sent = <String>[];

  /// While set, every address is refused with this.
  Failure? refusal;

  @override
  Future<Either<Failure, void>> register(String address) async {
    sent.add(address);
    return refusal == null ? const Right(null) : Left(refusal!);
  }
}

final class FakePushMemory implements PushMemory {
  FakePushMemory({this.registered = false});

  bool registered;

  @override
  Future<bool> isRegistered() async => registered;

  @override
  Future<void> setRegistered(bool value) async => registered = value;
}
