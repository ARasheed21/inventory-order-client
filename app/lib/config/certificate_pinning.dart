import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'package:core/core.dart';

/// Makes every HTTP client and WebSocket of the app check whose certificate
/// it talks to (Constitution VIII).
///
/// The check comes on top of the usual ones and before the first byte of a
/// request. Dio's `validateCertificate` comes after the request was sent, and
/// `badCertificateCallback` is only asked about certificates that are invalid.
final class PinnedHttpOverrides extends HttpOverrides {
  PinnedHttpOverrides({
    required this.hosts,
    required Iterable<String> pins,
    required void Function(CertificatePinException refused) onRefused,
    SecurityContext? trusted,
  }) : pins = pins.toSet(),
       _onRefused = onRefused,
       _trusted = trusted;

  /// The servers that are pinned. Others only need a valid certificate.
  final Set<String> hosts;

  /// The accepted [spkiFingerprint]s.
  final Set<String> pins;

  /// Called once for every host and key, although the app tries again and again.
  final void Function(CertificatePinException refused) _onRefused;
  final Set<(String, String)> _reported = <(String, String)>{};

  /// Tests trust their own certificates instead of those of the phone.
  final SecurityContext? _trusted;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final SecurityContext? trusted = context ?? _trusted;
    return super.createHttpClient(trusted)
      // Through a proxy, the connection would be made by someone else.
      ..findProxy = ((_) => 'DIRECT')
      ..connectionFactory = (Uri uri, _, _) => _connect(uri, trusted);
  }

  Future<ConnectionTask<Socket>> _connect(
    Uri uri,
    SecurityContext? trusted,
  ) async {
    final bool isPinned = hosts.contains(uri.host);
    if (!uri.isScheme('https')) {
      if (isPinned) throw _refuse(uri.host, 'no certificate');
      return Socket.startConnect(uri.host, uri.port);
    }
    final ConnectionTask<SecureSocket> connecting =
        await SecureSocket.startConnect(uri.host, uri.port, context: trusted);
    if (!isPinned) return connecting;
    return ConnectionTask.fromSocket(
      connecting.socket.then((SecureSocket socket) {
        final X509Certificate? certificate = socket.peerCertificate;
        final String fingerprint = certificate == null
            ? 'no certificate'
            : spkiFingerprint(certificate.der);
        if (pins.contains(fingerprint)) return socket;
        socket.destroy();
        throw _refuse(uri.host, fingerprint);
      }),
      connecting.cancel,
    );
  }

  CertificatePinException _refuse(String host, String fingerprint) {
    final CertificatePinException refused = CertificatePinException(
      host,
      fingerprint,
    );
    if (_reported.add((host, fingerprint))) _onRefused(refused);
    return refused;
  }
}

/// The SHA-256 of the public key in a certificate, in hex. It covers the whole
/// SubjectPublicKeyInfo, like the pins of browsers and Android.
String spkiFingerprint(Uint8List der) {
  // Certificate and TBSCertificate are sequences; go into both.
  int at = _DerElement(der, _DerElement(der, 0).content).content;
  // The version is optional and has the tag 0.
  if (der[at] == 0xA0) at = _DerElement(der, at).end;
  // Serial number, signature algorithm, issuer, validity and subject.
  for (int i = 0; i < 5; i++) {
    at = _DerElement(der, at).end;
  }
  final int end = _DerElement(der, at).end;
  return sha256.convert(Uint8List.sublistView(der, at, end)).toString();
}

/// Where the element of [der] at `start` has its content and its end.
final class _DerElement {
  factory _DerElement(Uint8List der, int start) {
    int length = der[start + 1];
    int content = start + 2;
    if (length >= 0x80) {
      // The first byte says how many bytes the length has.
      final int bytes = length & 0x7F;
      length = 0;
      for (int i = 0; i < bytes; i++) {
        length = length << 8 | der[content++];
      }
    }
    return _DerElement._(content, content + length);
  }

  const _DerElement._(this.content, this.end);

  final int content;
  final int end;
}

/// Thrown instead of a connection to a server with another key.
final class CertificatePinException implements IOException {
  const CertificatePinException(this.host, this.fingerprint);

  final String host;
  final String fingerprint;

  @override
  String toString() =>
      'CertificatePinException: the key of $host does not match any '
      'configured pin ($fingerprint)';
}

/// The pins of a release-like build, or `null` in development.
PinnedHttpOverrides? pinsFrom(EnvironmentConfig config, Reporter reporter) =>
    config.isReleaseLike
    ? PinnedHttpOverrides(
        hosts: <String>{config.apiBaseUrl.host, config.wsUrl.host},
        pins: config.certPins,
        // Otherwise a wrong pin would look like a bad connection to everyone.
        onRefused: reporter.recordError,
      )
    : null;
