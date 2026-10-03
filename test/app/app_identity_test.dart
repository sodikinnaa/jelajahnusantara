// Verifies generated app-identity files (scripts/generate_app_identity.py):
// sizes, alpha, safe zones and web/Android wiring. Decodes the real PNGs.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

final _root = Directory.current.path;
const _identity = 'assets/brands/history/app_identity';
const _res = 'android/app/src/history/res';

class _Png {
  _Png(this.width, this.height, this.colorType, this.rgba);
  final int width, height, colorType;
  final Uint8List rgba;
  int alpha(int x, int y) => rgba[(y * width + x) * 4 + 3];
}

Future<_Png> _load(String rel) async {
  final bytes = File('$_root/$rel').readAsBytesSync();
  final header = ByteData.sublistView(bytes, 16, 26);
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  final data = await frame.image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  return _Png(
    header.getUint32(0),
    header.getUint32(4),
    bytes[25],
    data!.buffer.asUint8List(),
  );
}

int _opaqueOutsideCircle(_Png p, double diameter) {
  final cx = p.width / 2, cy = p.height / 2, r = diameter / 2;
  var n = 0;
  for (var y = 0; y < p.height; y++) {
    for (var x = 0; x < p.width; x++) {
      final dx = x + .5 - cx, dy = y + .5 - cy;
      if (p.alpha(x, y) > 0 && dx * dx + dy * dy > r * r) n++;
    }
  }
  return n;
}

void main() {
  Future<_Png> load(String rel) async =>
      (await (TestWidgetsFlutterBinding.ensureInitialized().runAsync(
        () => _load(rel),
      )))!;

  testWidgets('web favicons & PWA icons: sizes, alpha, maskable safe zone', (
    tester,
  ) async {
    for (final (rel, size) in [
      ('web/favicon.png', 32),
      ('web/icons/favicon-16.png', 16),
      ('web/icons/favicon-48.png', 48),
      ('web/icons/Icon-192.png', 192),
      ('web/icons/Icon-512.png', 512),
    ]) {
      final p = await load(rel);
      expect([p.width, p.height], [size, size], reason: rel);
      expect(p.colorType, 6, reason: '$rel RGBA');
      expect(p.alpha(0, 0), 0, reason: '$rel transparent rounded corner');
      expect(p.alpha(size ~/ 2, size ~/ 2), 255, reason: '$rel opaque centre');
    }
    for (final size in [192, 512]) {
      final p = await load('web/icons/Icon-maskable-$size.png');
      expect([p.width, p.height], [size, size]);
      expect(p.alpha(0, 0), 255, reason: 'maskable must be full-bleed');
      expect(p.alpha(size - 1, size - 1), 255);
    }
    final apple = await load('web/icons/apple-touch-icon.png');
    expect([apple.width, apple.colorType], [180, 2], reason: 'opaque RGB');
  });

  test('favicon.ico holds 16, 32 and 48 px PNG images', () {
    final b = File('$_root/web/favicon.ico').readAsBytesSync();
    final d = ByteData.sublistView(b);
    expect(d.getUint16(2, Endian.little), 1);
    final count = d.getUint16(4, Endian.little);
    final sizes = [for (var i = 0; i < count; i++) b[6 + 16 * i]];
    expect(sizes, [16, 32, 48]);
    final firstOffset = d.getUint32(6 + 12, Endian.little);
    expect(b.sublist(firstOffset, firstOffset + 4), [0x89, 0x50, 0x4E, 0x47]);
  });

  test('web manifest & index.html reference existing icon files', () {
    final m =
        jsonDecode(File('$_root/web/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    final icons = (m['icons'] as List).cast<Map<String, dynamic>>();
    expect(icons.where((i) => i['purpose'] == 'maskable'), hasLength(2));
    for (final i in icons) {
      expect(File('$_root/web/${i['src']}').existsSync(), isTrue);
    }
    final html = File('$_root/web/index.html').readAsStringSync();
    for (final href in [
      'favicon.ico',
      'favicon.png',
      'icons/favicon-16.png',
      'icons/favicon-48.png',
      'icons/apple-touch-icon.png',
    ]) {
      expect(html, contains('href="$href"'));
      expect(File('$_root/web/$href').existsSync(), isTrue, reason: href);
    }
  });

  testWidgets('android history flavor: legacy + adaptive foreground', (
    tester,
  ) async {
    const legacy = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final MapEntry(key: d, value: s) in legacy.entries) {
      final p = await load('$_res/mipmap-$d/ic_launcher.png');
      expect([p.width, p.height], [s, s], reason: d);
      final fg = await load('$_res/mipmap-$d/ic_launcher_foreground.png');
      final canvas = s * 108 ~/ 48;
      expect([fg.width, fg.height], [canvas, canvas], reason: '$d fg');
      expect(fg.colorType, 6);
      expect(fg.alpha(0, 0), 0, reason: 'transparent foreground canvas');
      expect(
        _opaqueOutsideCircle(fg, 66 * canvas / 108),
        0,
        reason: '$d: artwork must stay inside the 66dp safe zone',
      );
    }
    final xml = File(
      '$_root/$_res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(xml, contains('@mipmap/ic_launcher_foreground'));
    expect(xml, contains('@color/ic_launcher_background'));
    expect(
      File('$_root/$_res/values/ic_launcher_background.xml').readAsStringSync(),
      contains('name="ic_launcher_background">#'),
    );
    // History-only wiring: main/res keeps no adaptive override.
    expect(
      Directory(
        '$_root/android/app/src/main/res/mipmap-anydpi-v26',
      ).existsSync(),
      isFalse,
    );
    final play = await load('$_identity/android/play_store_512.png');
    expect([play.width, play.colorType], [512, 2]);
  });

  test('identity manifest records source hash, crop boxes and licence', () {
    final m =
        jsonDecode(File('$_root/$_identity/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    expect((m['source'] as Map)['sha256'], hasLength(64));
    final panels = m['panels'] as Map<String, dynamic>;
    for (final p in [
      'main_icon',
      'favicon_panel',
      'logo_wordmark',
      'icon_mark',
    ]) {
      expect((panels[p] as Map)['box_x0y0x1y1'], hasLength(4), reason: p);
    }
    expect(m['_status'], contains('UNKNOWN'));
    expect(
      (m['files'] as Map).keys.where((k) => k.contains('UPSCALED')),
      isNotEmpty,
      reason: 'the only upscale must be labelled',
    );
  });
}
