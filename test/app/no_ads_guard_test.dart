// V1 ADS OFF guard: static checks over the real project files.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final root = Directory.current.path;

  test('pubspec has no ads SDK dependency', () {
    final pubspec = File('$root/pubspec.yaml').readAsStringSync();
    final lock = File('$root/pubspec.lock').readAsStringSync();
    final depKey = RegExp(r'^\s+google_mobile_ads\s*:', multiLine: true);
    expect(depKey.hasMatch(pubspec), isFalse);
    expect(lock.contains('google_mobile_ads'), isFalse);
  });

  test('no Dart source references an ads SDK or ad unit ids', () {
    final offenders = <String>[];
    for (final f in Directory('$root/lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      if (src.contains('google_mobile_ads') ||
          src.contains('MobileAds') ||
          src.contains('ca-app-pub-') ||
          src.contains('RewardedAd') ||
          src.contains('InterstitialAd')) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });

  test('AndroidManifest has no AdMob APPLICATION_ID', () {
    for (final f in Directory(
      '$root/android/app/src',
    ).listSync(recursive: true)) {
      if (f is File && f.path.endsWith('AndroidManifest.xml')) {
        expect(
          f.readAsStringSync().contains('com.google.android.gms.ads'),
          isFalse,
          reason: f.path,
        );
      }
    }
  });

  test('bundled game config keeps adsEnabled false and loads no ads.json', () {
    final config =
        jsonDecode(
              File(
                '$root/assets/content/history_id/config.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    expect((config['features'] as Map)['adsEnabled'], isFalse);
    final assetFiles = Directory(
      '$root/assets',
    ).listSync(recursive: true).map((e) => e.path);
    expect(assetFiles.where((p) => p.endsWith('ads.json')), isEmpty);
  });

  test('UI copy contains no watch-ad call to action', () {
    final pattern = RegExp(
      r'tonton iklan|watch ad|iklan berhadiah',
      caseSensitive: false,
    );
    final offenders = <String>[];
    for (final f in Directory('$root/lib').listSync(recursive: true)) {
      if (f is File && f.path.endsWith('.dart')) {
        if (pattern.hasMatch(f.readAsStringSync())) offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
