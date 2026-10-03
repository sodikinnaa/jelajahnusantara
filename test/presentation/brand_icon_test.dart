import 'dart:convert';
import 'dart:io';

import 'package:eduquest/core/theme/brand_theme.dart';
import 'package:eduquest/presentation/theme/app_theme.dart';
import 'package:eduquest/presentation/widgets/brand_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _root = Directory.current.path;
const _brandDir = 'assets/brands/history';

BrandTheme _realBrand() => BrandTheme.fromJsonString(
  File('$_root/$_brandDir/theme.json').readAsStringSync(),
);

Future<void> _pump(WidgetTester tester, BrandTheme brand, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(brand),
        home: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  test('brand pack maps icon slots to bundled, provenance-tracked files', () {
    final brand = _realBrand();
    expect(brand.icons, isNotEmpty);
    final manifest =
        jsonDecode(
              File('$_root/$_brandDir/icons/MANIFEST.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final files = (manifest['files'] as Map<String, dynamic>);
    for (final path in brand.icons.values) {
      expect(path, startsWith('$_brandDir/icons/'));
      expect(File('$_root/$path').existsSync(), isTrue, reason: path);
      final name = path.split('/').last;
      expect(files.containsKey(name), isTrue, reason: '$name not in manifest');
      expect(
        (files[name] as Map)['source'],
        startsWith('mockup/EduQuest_Design_Kit/icons/'),
      );
    }
  });

  test('out-of-scope kit icons are not bundled (shop, ads, kid mode, '
      'content download, energy, language)', () {
    final dir = Directory('$_root/$_brandDir/icons');
    final names = dir.existsSync()
        ? dir.listSync().map((e) => e.path.split('/').last).toList()
        : <String>[];
    for (final banned in [
      'nav_toko',
      'set_mode_anak',
      'set_unduh_konten',
      'hud_energi',
      'set_bahasa',
    ]) {
      expect(names.where((n) => n.contains(banned)), isEmpty, reason: banned);
    }
  });

  testWidgets('configured slot renders the brand image', (tester) async {
    final brand = _realBrand();
    expect(brand.iconAsset(IconSlots.coin), isNotNull);
    await _pump(
      tester,
      brand,
      const BrandIcon(IconSlots.coin, fallback: Icons.monetization_on),
    );
    expect(
      find.byKey(const ValueKey('brand-icon-${IconSlots.coin}')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.monetization_on), findsNothing);
  });

  testWidgets('unconfigured slot falls back to the Material icon', (
    tester,
  ) async {
    await _pump(
      tester,
      BrandTheme.fallback,
      const BrandIcon('nav.unknown', fallback: Icons.home_rounded),
    );
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
  });

  testWidgets('broken asset path falls back instead of crashing', (
    tester,
  ) async {
    final brand = BrandTheme.fromJsonString(
      jsonEncode({
        'icons': {IconSlots.coin: '$_brandDir/icons/does_not_exist.png'},
      }),
    );
    await _pump(
      tester,
      brand,
      const BrandIcon(IconSlots.coin, fallback: Icons.monetization_on),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.monetization_on), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
