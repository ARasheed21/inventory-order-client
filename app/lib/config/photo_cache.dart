import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// The product photos on this phone. They stay after signing out, because they
/// are public.
///
/// Made when the first photo is shown, so after `main` has set the pins that
/// its HTTP client has to follow.
final Provider<BaseCacheManager> photoCacheProvider =
    Provider<BaseCacheManager>(
      (Ref ref) => CacheManager(
        Config(
          'productPhotos',
          stalePeriod: const Duration(days: 30),
          maxNrOfCacheObjects: 500,
          fileService: photoDownloads(),
        ),
      ),
    );

/// Downloads that fail when nothing arrives for [patience]. Only ten run at
/// once, so ones that never end would keep all others waiting.
FileService photoDownloads({Duration patience = const Duration(seconds: 15)}) =>
    HttpFileService(httpClient: _ImpatientClient(patience));

class _ImpatientClient extends http.BaseClient {
  _ImpatientClient(this._patience);

  final Duration _patience;
  final http.Client _client = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final Future<http.StreamedResponse> answer = _client.send(request);
    final http.StreamedResponse response;
    try {
      response = await answer.timeout(_patience);
    } on TimeoutException {
      // One that still comes would keep its connection open.
      answer.then((late) => late.stream.listen(null).cancel()).ignore();
      rethrow;
    }
    return http.StreamedResponse(
      response.stream.timeout(_patience),
      response.statusCode,
      contentLength: response.contentLength,
      request: response.request,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _client.close();
}
