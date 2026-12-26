import 'dart:typed_data';

import 'package:file/memory.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// Photos in memory, by their address. Any other address cannot be reached.
final class FakePhotoCache extends Fake implements BaseCacheManager {
  FakePhotoCache() {
    // Flutter's own cache lives longer than one test.
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }

  /// Has the first [count] photos of the fake shop.
  void add(int count) {
    for (int n = 1; n <= count; n++) {
      files['https://shop/$n/small'] = pictureOf(480, 480);
      files['https://shop/$n/large'] = pictureOf(1200, 1200);
    }
  }

  final Map<String, Uint8List> files = <String, Uint8List>{};

  /// Every address that was asked for, in order.
  final List<String> asked = <String>[];

  final MemoryFileSystem _disk = MemoryFileSystem();

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) async* {
    asked.add(url);
    final Uint8List? bytes = files[url];
    if (bytes == null) {
      throw const HttpExceptionWithStatus(503, 'No connection');
    }
    yield FileInfo(
      _disk.file('${asked.length}')..writeAsBytesSync(bytes),
      FileSource.Online,
      DateTime(2100),
      url,
    );
  }
}

/// A white picture, as a BMP file because that needs no compression.
Uint8List pictureOf(int width, int height) {
  const int header = 54;
  final int row = (width * 3 + 3) ~/ 4 * 4;
  final int size = header + row * height;
  final ByteData file = ByteData(size)
    ..setUint16(0, 0x424D)
    ..setUint32(2, size, Endian.little)
    ..setUint32(10, header, Endian.little)
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, width, Endian.little)
    ..setInt32(22, height, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little)
    ..setUint32(34, row * height, Endian.little);
  return file.buffer.asUint8List()..fillRange(header, size, 0xFF);
}

/// Lets photos load. Decoding happens outside of the clock of the tests.
Future<void> loadPhotos(WidgetTester tester) async {
  final ImageCache loading = PaintingBinding.instance.imageCache;
  for (int i = 0; i < 5 || i < 200 && loading.pendingImageCount > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// The widths of the pictures inside [parent], as they were decoded.
List<int> photoWidths(WidgetTester tester, [Finder? parent]) => tester
    .widgetList<RawImage>(
      parent == null
          ? find.byType(RawImage)
          : find.descendant(of: parent, matching: find.byType(RawImage)),
    )
    .map((RawImage raw) => raw.image?.width)
    .nonNulls
    .toList();
