// Platform-neutral opening policy for the web database (unit-tested on the VM).
//
// Root cause it guards against (drift 2.31.0, lib/src/web/wasm_setup.dart):
// `WasmDatabaseOpener.probe()` awaits the drift workers' compatibility replies
// with no timeout, and the workers' feature checks (OPFS / IndexedDB) do not
// reply on every failure path. A silent worker therefore hangs
// `WasmDatabase.open` forever, and with it the app bootstrap.
import 'dart:async';

class WebOpenTimeouts {
  const WebOpenTimeouts({
    this.probe = const Duration(seconds: 8),
    this.open = const Duration(seconds: 20),
  });
  final Duration probe;
  final Duration open;
}

/// Thrown when the web database cannot be opened in time. The message is shown
/// on the bootstrap error screen instead of an endless blank/loading screen.
class WebDatabaseOpenException implements Exception {
  const WebDatabaseOpenException(this.stage, this.cause);
  final String stage;
  final Object cause;

  @override
  String toString() =>
      'Database web gagal dibuka (tahap: $stage). Penyebab: $cause';
}

/// 1. Probe drift workers (bounded by [WebOpenTimeouts.probe]).
/// 2. Probe OK -> open through the probed (worker) implementation.
///    A hang here is an error, NOT a fallback: a serve request was already
///    sent to a worker, so opening a second writer could corrupt data.
/// 3. Probe failed/timed out -> nothing was served yet, so it is safe to host
///    the database on the main thread ([fallback]).
Future<T> openWithFallback<P, T>({
  required Future<P> Function() probe,
  required Future<T> Function(P probed) openProbed,
  required Future<T> Function() fallback,
  required void Function(String message) log,
  WebOpenTimeouts timeouts = const WebOpenTimeouts(),
}) async {
  P probed;
  try {
    log('probing drift workers (timeout ${timeouts.probe.inSeconds}s)');
    probed = await probe().timeout(timeouts.probe);
  } catch (e) {
    log('worker probe failed: $e -> main-thread IndexedDB fallback');
    try {
      return await fallback().timeout(timeouts.open);
    } catch (e2) {
      throw WebDatabaseOpenException('fallback main-thread IndexedDB', e2);
    }
  }
  try {
    final result = await openProbed(probed).timeout(timeouts.open);
    log('opened via drift worker');
    return result;
  } catch (e) {
    throw WebDatabaseOpenException('open via drift worker', e);
  }
}
