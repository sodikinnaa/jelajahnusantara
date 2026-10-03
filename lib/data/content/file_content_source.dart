// Disk-backed content source (dart:io). For tests/tooling and native-only
// use; kept out of content_pack_loader.dart so the loader stays web-safe.
import 'dart:io';

import 'content_pack_loader.dart';

export 'content_pack_loader.dart';

/// Reads pack files from a directory on disk.
class FileContentSource implements ContentSource {
  FileContentSource(this.rootDir);
  final String rootDir;

  @override
  Future<String> read(String relativePath) =>
      File('$rootDir/$relativePath').readAsString();
}
