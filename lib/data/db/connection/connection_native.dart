import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Native: `$name.sqlite` in the app documents directory (drift_flutter).
QueryExecutor openPlatformExecutor(String name) => driftDatabase(name: name);
