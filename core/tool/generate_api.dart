import 'dart:io';

const String _version = '7.25.0';
const String _jarUrl =
    'https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/'
    '$_version/openapi-generator-cli-$_version.jar';

/// Regenerates `lib/data/network/generated` from `contracts/api/openapi.yaml`.
///
/// Needs Java. Run from `core/` after every contract change:
///   dart run tool/generate_api.dart
///   dart run build_runner build --delete-conflicting-outputs
///   dart format .
Future<void> main() async {
  final File contract = File('../contracts/api/openapi.yaml');
  if (!contract.existsSync()) {
    stderr.writeln(
      'Run this from core/, with the contracts submodule checked out.',
    );
    exit(1);
  }

  final Directory work = Directory('.dart_tool/openapi')
    ..createSync(recursive: true);
  final File jar = File('${work.path}/openapi-generator-cli-$_version.jar');
  if (!jar.existsSync()) await _download(jar);

  final Directory output = Directory('${work.path}/out');
  if (output.existsSync()) output.deleteSync(recursive: true);
  final ProcessResult result = await Process.run('java', <String>[
    '-jar',
    jar.path,
    'generate',
    '-i',
    contract.path,
    '-g',
    'dart-dio',
    '-o',
    output.path,
    '--additional-properties=pubName=core,serializationLibrary=built_value',
  ]);
  if (result.exitCode != 0) {
    stderr.writeln(result.stderr);
    exit(result.exitCode);
  }

  final Directory target = Directory('lib/data/network/generated/src');
  if (target.existsSync()) target.deleteSync(recursive: true);
  final String source = '${output.path}/lib/src';
  int count = 0;
  for (final FileSystemEntity entity in Directory(
    source,
  ).listSync(recursive: true)) {
    if (entity is! File) continue;
    final String relative = entity.path
        .substring(source.length)
        .replaceAll(r'\', '/');
    File('${target.path}$relative')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        entity.readAsStringSync().replaceAll(
          'package:core/src/',
          'package:core/data/network/generated/src/',
        ),
      );
    count++;
  }
  stdout.writeln('Wrote $count files to ${target.path}');
}

Future<void> _download(File jar) async {
  final HttpClient client = HttpClient();
  final File partial = File('${jar.path}.part');
  try {
    final HttpClientResponse response = await (await client.getUrl(
      Uri.parse(_jarUrl),
    )).close();
    if (response.statusCode != 200) {
      throw HttpException(
        'HTTP ${response.statusCode}',
        uri: Uri.parse(_jarUrl),
      );
    }
    await response.pipe(partial.openWrite());
    partial.renameSync(jar.path);
  } finally {
    client.close();
  }
}
