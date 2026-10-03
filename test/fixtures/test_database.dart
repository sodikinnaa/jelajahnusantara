// Shared helpers for opening real Drift databases in VM tests.
//
// The host only ships `libsqlite3.so.0` (no unversioned `libsqlite3.so`
// dev symlink), so the sqlite3 loader is pointed at it explicitly.
import 'dart:ffi';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:eduquest/data/db/app_database.dart';
// sqlite3 is a transitive dependency of drift (resolved in pubspec.lock).
// ignore: depend_on_referenced_packages
import 'package:sqlite3/open.dart';

bool _configured = false;

void configureSqliteForTests() {
  if (_configured) return;
  _configured = true;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (Platform.isLinux) {
    open.overrideFor(OperatingSystem.linux, () {
      for (final name in ['libsqlite3.so', 'libsqlite3.so.0']) {
        try {
          return DynamicLibrary.open(name);
        } on ArgumentError {
          continue;
        }
      }
      throw StateError('No system libsqlite3 found');
    });
  }
}

AppDatabase openMemoryDb() {
  configureSqliteForTests();
  return AppDatabase(NativeDatabase.memory());
}

AppDatabase openFileDb(File file) {
  configureSqliteForTests();
  return AppDatabase(NativeDatabase(file));
}

/// A fresh temp directory removed by the caller (use addTearDown).
Directory createTempDbDir() =>
    Directory.systemTemp.createTempSync('eduquest_db_');
