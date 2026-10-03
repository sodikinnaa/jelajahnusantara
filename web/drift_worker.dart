// Drift web worker entrypoint (documented setup for drift 2.31.0:
// WasmDatabase.workerMainForOpen). Compiled to web/drift_worker.js with:
//   dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js
import 'package:drift/wasm.dart';

void main() => WasmDatabase.workerMainForOpen();
