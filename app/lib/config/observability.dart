import 'package:app_telemetry_firebase/app_telemetry_firebase.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:flutter/services.dart';

import 'certificate_pinning.dart';

/// Crash reports and analytics of a release-like build. Development only uses the console.
Future<Telemetry> startTelemetry(EnvironmentConfig config) async =>
    config.isReleaseLike
    ? startFirebaseTelemetry(
        crashReports: true,
        analytics: true,
        describeError: describeError,
      )
    : Telemetry.console();

/// What a crash report may say about errors that this app knows. Everything
/// else is reported by its type only, because an error can repeat private data:
/// a failed save holds the values, such as an address.
String? describeError(Object error) => switch (error) {
  final SqliteException e => 'SqliteException(${e.extendedResultCode})',
  final DriftRemoteException e => describeError(e.remoteCause),
  final CertificatePinException e => '$e',
  final DioException e => <Object?>[
    'DioException',
    e.type.name,
    ?e.response?.statusCode,
  ].join(' '),
  final PlatformException e => 'PlatformException ${e.code}',
  // The text for a live message that was not understood, see `hint.dart`.
  final UnknownFailure e => e.userMessage,
  _ => null,
};
