// Web: drift worker setup with bounded probing and a main-thread fallback.
// Assets: web/sqlite3.wasm (sqlite3 2.9.4) and web/drift_worker.js (compiled
// from web/drift_worker.dart against drift 2.31.0).
import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/foundation.dart';
import 'package:sqlite3/wasm.dart';

import 'web_open_strategy.dart';

final _sqlite3Uri = Uri.parse('sqlite3.wasm');
final _workerUri = Uri.parse('drift_worker.js');

void _log(String m) => debugPrint('[drift-web] $m');

QueryExecutor openPlatformExecutor(String name) => DatabaseConnection.delayed(
  openWithFallback<WasmProbeResult, DatabaseConnection>(
    probe: () => WasmDatabase.probe(
      sqlite3Uri: _sqlite3Uri,
      driftWorkerUri: _workerUri,
      databaseName: name,
    ),
    openProbed: (probed) {
      final impl = _selectStorage(probed, name);
      _log(
        'storage=$impl missing=${probed.missingFeatures} '
        'existing=${probed.existingDatabases}',
      );
      return probed.open(impl, name);
    },
    fallback: () async {
      // Same layout as drift's own IndexedDB modes (IndexedDbFileSystem named
      // after the database, file '/database'), so progress is shared with
      // sessions that opened through the worker with IndexedDB storage.
      final sqlite3 = await WasmSqlite3.loadFromUrl(_sqlite3Uri);
      final fs = await IndexedDbFileSystem.open(dbName: name);
      sqlite3.registerVirtualFileSystem(fs, makeDefault: true);
      _log('opened on main thread (IndexedDB "$name")');
      return DatabaseConnection(
        WasmDatabase(sqlite3: sqlite3, path: '/database', fileSystem: fs),
      );
    },
    log: _log,
  ),
);

/// Mirrors `WasmDatabase.open` (drift 2.31.0): best available implementation,
/// but keep the storage API of an existing database to avoid data loss.
WasmStorageImplementation _selectStorage(WasmProbeResult p, String name) {
  final available = [...p.availableStorages]
    ..sort((a, b) => a.index.compareTo(b.index));
  for (final (api, dbName) in p.existingDatabases) {
    if (dbName != name) continue;
    for (final impl in available) {
      if (impl.storageApi == api) return impl;
    }
  }
  return available.firstOrNull ?? WasmStorageImplementation.inMemory;
}
