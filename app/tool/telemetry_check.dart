import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/config/app_env.dart';
import 'package:inventory_app/config/observability.dart';

/// Sends one screen, one event, one handled and one uncaught test error to the
/// app's Firebase project.
/// Another start file, so that no release has a hidden way to crash:
///
///     flutter run --release -t tool/telemetry_check.dart --dart-define=...
///
/// Close and open it again, because reports leave the phone at the next start.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final Telemetry telemetry = await startTelemetry(AppEnv.load());
  runApp(
    const MaterialApp(
      home: Scaffold(body: Center(child: Text('Telemetry check'))),
    ),
  );
  await Future<void>.delayed(const Duration(seconds: 3));
  telemetry
    ..screen('/telemetry_check')
    ..track(const _TestEvent());
  telemetry.log(AppLogLevel.info, 'telemetry_check.started');
  try {
    throw StateError('Telemetry check: a handled test error');
  } on StateError catch (error, stackTrace) {
    telemetry.recordError(error, stackTrace: stackTrace);
  }
  await telemetry.idle;
  throw StateError('Telemetry check: an uncaught test error');
}

/// Not a [ShopEvent], so that it is in no funnel.
final class _TestEvent extends AnalyticsEvent {
  const _TestEvent() : super('telemetry_check');
}
