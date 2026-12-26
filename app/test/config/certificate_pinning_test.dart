import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/certificate_pinning.dart';

/// Made with OpenSSL for these tests only. `renewed` has the key of `server`;
/// `other` has another one. The hashes come from the command in the README.
const String _tls = 'test/config/tls';
const String _key =
    '849d236a11642a93752f4a66f5e1127514de6a98edc0faa7ee8fe303cbadd9d2';
const String _otherKey =
    '3415ce88d078d1e858cfd87387fdb204c2b150a1f2f9dba6a9bbf6f0ba633bdf';

SecurityContext _trusting(List<String> names) {
  final SecurityContext context = SecurityContext(withTrustedRoots: false);
  for (final String name in names) {
    context.setTrustedCertificates('$_tls/$name.pem');
  }
  return context;
}

/// Opens a WebSocket like the live connection does, and returns the error.
///
/// All WebSockets of an isolate share one HTTP client, made with the first of
/// them. The test runner has already used it here, so this needs a new isolate,
/// which is like a new start of the app.
Future<String?> _openWebSocket(String address, String pin) =>
    Isolate.run(() async {
      HttpOverrides.global = PinnedHttpOverrides(
        hosts: <String>{'localhost'},
        pins: <String>[pin],
        onRefused: (_) {},
        trusted: _trusting(<String>['other']),
      );
      try {
        await (await WebSocket.connect('wss://$address/ws')).close();
        return null;
      } on Object catch (error) {
        return '$error';
      }
    });

void main() {
  final List<CertificatePinException> refused = <CertificatePinException>[];
  final List<String> received = <String>[];
  late HttpServer server;

  /// A server at `localhost`, which answers everything.
  Future<String> serve(String certificate) async {
    server = await HttpServer.bindSecure(
      'localhost',
      0,
      SecurityContext()
        ..useCertificateChain('$_tls/$certificate.pem')
        ..usePrivateKey('$_tls/$certificate.p12', password: 'test'),
    );
    addTearDown(() => server.close(force: true));
    server.listen((HttpRequest request) async {
      received.add(await utf8.decodeStream(request));
      if (WebSocketTransformer.isUpgradeRequest(request)) {
        await (await WebSocketTransformer.upgrade(request)).close();
      } else {
        request.response.write('hello');
        await request.response.close();
      }
    }, onError: (_) {});
    return 'localhost:${server.port}';
  }

  /// Lets the app trust [trusted] and pins [pins] for [host].
  void pin(
    List<String> pins, {
    required List<String> trusted,
    String host = 'localhost',
  }) {
    HttpOverrides.global = PinnedHttpOverrides(
      hosts: <String>{host},
      pins: pins,
      onRefused: refused.add,
      trusted: _trusting(trusted),
    );
    addTearDown(() => HttpOverrides.global = null);
  }

  Future<String?> post(String address) async => (await Dio().post<String>(
    'https://$address/login',
    data: 'password',
  )).data;

  final Matcher failsToConnect = throwsA(
    isA<DioException>().having(
      (DioException e) => mapDioError(e),
      'failure',
      isA<NetworkFailure>(),
    ),
  );

  setUp(() {
    refused.clear();
    received.clear();
  });

  test('talks to a server with a pinned key', () async {
    final String address = await serve('server');
    pin(<String>[_otherKey, _key], trusted: <String>['server']);
    expect(await post(address), 'hello');
    expect(received, <String>['password']);
    expect(refused, isEmpty);
  });

  test('also after its certificate was renewed', () async {
    final String address = await serve('renewed');
    pin(<String>[_key], trusted: <String>['renewed']);
    expect(await post(address), 'hello');
  });

  test('sends nothing to a server with another key', () async {
    final String address = await serve('other');
    pin(<String>[_key], trusted: <String>['other']);
    await expectLater(post(address), failsToConnect);
    expect(received, isEmpty);
    expect(refused.single.host, 'localhost');
    expect(refused.single.fingerprint, _otherKey);

    // Every retry would report it again, from every phone.
    await expectLater(post(address), failsToConnect);
    expect(received, isEmpty);
    expect(refused, hasLength(1));
  });

  test('a pin does not replace a valid certificate', () async {
    final String address = await serve('server');
    pin(<String>[_key], trusted: <String>['other']);
    await expectLater(post(address), failsToConnect);
    expect(received, isEmpty);
  });

  test('never sends anything to a pinned host without TLS', () async {
    final HttpServer plain = await HttpServer.bind('localhost', 0);
    addTearDown(() => plain.close(force: true));
    plain.listen((HttpRequest request) => received.add(request.uri.path));
    pin(<String>[_key], trusted: <String>['server']);
    await expectLater(
      Dio().get<String>('http://localhost:${plain.port}/'),
      failsToConnect,
    );
    expect(received, isEmpty);
  });

  test('covers the photos', () async {
    final String address = await serve('server');
    Future<int> photo() async =>
        (await HttpFileService().get('https://$address/a/small')).statusCode;
    pin(<String>[_key], trusted: <String>['server']);
    expect(await photo(), 200);

    received.clear();
    pin(<String>[_otherKey], trusted: <String>['server']);
    await expectLater(photo(), throwsException);
    expect(received, isEmpty);
    expect(refused.single.fingerprint, _key);
  });

  test('covers the live connection', () async {
    final String address = await serve('other');
    expect(await _openWebSocket(address, _otherKey), isNull);
    expect(received, hasLength(1));
    expect(await _openWebSocket(address, _key), contains(_otherKey));
    expect(received, hasLength(1));
  });

  test('leaves other servers alone, such as the one for crashes', () async {
    final String address = await serve('other');
    pin(<String>[_key], trusted: <String>['other'], host: 'api.example.com');
    expect(await post(address), 'hello');

    pin(<String>[_key], trusted: <String>['server'], host: 'api.example.com');
    await expectLater(post(address), failsToConnect);
  });

  group('from the configuration', () {
    EnvironmentConfig config(String environment) =>
        EnvironmentConfig.fromEnvironment(
          lookup: <String, String>{
            'API_BASE_URL': 'https://api.example.com/api',
            'WS_URL': 'wss://live.example.com/api/ws/websocket',
            'SENTRY_DSN': 'https://k@sentry.example.com/1',
            'CERT_PINS': _key,
            'APP_ENV': environment,
          },
        );

    test('a release pins the servers of the API', () {
      final PinnedHttpOverrides pinned = pinsFrom(
        config('staging'),
        const ConsoleReporter(),
      )!;
      expect(pinned.hosts, <String>{'api.example.com', 'live.example.com'});
      expect(pinned.pins, <String>{_key});
    });

    test('development pins nothing', () {
      expect(pinsFrom(config('dev'), const ConsoleReporter()), isNull);
    });
  });
}
