// Picks the platform database executor at compile time.
export 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';
