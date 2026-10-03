import 'package:flutter/services.dart';

import '../../data/content/content_pack_loader.dart';

/// Reads content pack files from the Flutter asset bundle.
class AssetContentSource implements ContentSource {
  AssetContentSource(this.bundle);
  final AssetBundle bundle;

  @override
  Future<String> read(String relativePath) =>
      bundle.loadString(relativePath, cache: false);
}
