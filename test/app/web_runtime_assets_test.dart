// Regression guard for the Drift web runtime (AppDatabase.openNamed uses
// DriftWebOptions(sqlite3Wasm: 'sqlite3.wasm', driftWorker: 'drift_worker.js')).
// Without both files in web/, the web build compiles but cannot open the DB.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _lockedVersion(String lock, String package) {
  final m = RegExp(
    '\\n  $package:\\n(?:    .*\\n)*?    version: "([^"]+)"',
  ).firstMatch(lock);
  if (m == null) throw StateError('$package not in pubspec.lock');
  return m.group(1)!;
}

void main() {
  final root = Directory.current.path;
  final lock = File('$root/pubspec.lock').readAsStringSync();
  final manifest =
      jsonDecode(File('$root/web/web_runtime_assets.json').readAsStringSync())
          as Map<String, dynamic>;

  test('web asset manifest matches locked drift/sqlite3 versions', () {
    expect(manifest['drift'], _lockedVersion(lock, 'drift'));
    expect(manifest['sqlite3'], _lockedVersion(lock, 'sqlite3'));
    expect(
      (manifest['sqlite3Wasm'] as Map)['source'],
      contains('sqlite3-${_lockedVersion(lock, 'sqlite3')}/sqlite3.wasm'),
    );
  });

  test('drift worker entrypoint and compiled worker are present', () {
    final src = File('$root/web/drift_worker.dart').readAsStringSync();
    expect(src, contains('WasmDatabase.workerMainForOpen'));
    final js = File('$root/web/drift_worker.js');
    expect(
      js.existsSync(),
      isTrue,
      reason:
          'run the build command in '
          'web/web_runtime_assets.json',
    );
    expect(js.lengthSync(), greaterThan(10000));
    // No local-path leaking compile side outputs shipped with the web build.
    expect(File('$root/web/drift_worker.js.deps').existsSync(), isFalse);
  });

  test('sqlite3.wasm is present and is a WebAssembly binary', () {
    final wasm = File('$root/web/sqlite3.wasm');
    expect(
      wasm.existsSync(),
      isTrue,
      reason:
          'web/sqlite3.wasm missing: download '
          '${(manifest['sqlite3Wasm'] as Map)['source']}',
    );
    final head = wasm.openSync().readSync(4);
    expect(head, [0x00, 0x61, 0x73, 0x6d], reason: 'not a wasm binary');
  });
}
