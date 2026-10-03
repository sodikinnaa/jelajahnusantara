import 'dart:convert';

import 'package:flutter/material.dart';

/// Brand pack palette loaded from assets/brands/{brandPack}/theme.json.
/// Widgets read colours from here (via brandThemeProvider) instead of
/// hardcoding product-specific colours.
class BrandTheme {
  const BrandTheme({
    required this.navy,
    required this.navyLight,
    required this.gold,
    required this.goldDark,
    required this.orange,
    required this.green,
    required this.greenDark,
    required this.blue,
    required this.blueDark,
    required this.red,
    required this.cream,
    required this.parchment,
    required this.skyTop,
    required this.skyBottom,
    required this.textDark,
    required this.mascotEmoji,
    required this.avatars,
    this.icons = const {},
  });

  /// Semantic icon slot -> bundled asset path (brand pack `icons` map).
  /// Slots are generic UI roles (e.g. `hud.coin`, `nav.home`), never topic
  /// specific. Missing slots fall back to built-in Material icons.
  final Map<String, String> icons;

  String? iconAsset(String slot) => icons[slot];

  final Color navy;
  final Color navyLight;
  final Color gold;
  final Color goldDark;
  final Color orange;
  final Color green;
  final Color greenDark;
  final Color blue;
  final Color blueDark;
  final Color red;
  final Color cream;
  final Color parchment;
  final Color skyTop;
  final Color skyBottom;
  final Color textDark;

  /// Placeholder mascot glyph until licensed mascot art exists in the pack.
  final String mascotEmoji;

  /// avatarId -> display info (placeholder glyph + colour, no licensed art yet).
  final Map<String, BrandAvatar> avatars;

  BrandAvatar avatar(String id) =>
      avatars[id] ?? avatars.values.firstOrNull ?? fallbackAvatar;

  static const fallbackAvatar = BrandAvatar(
    id: 'avatar_default',
    name: 'Petualang',
    emoji: '🧭',
    color: Color(0xFFF2A93B),
  );

  static Color _hex(Object? v, Color fallback) {
    if (v is! String) return fallback;
    final s = v.replaceFirst('#', '');
    final parsed = int.tryParse(s.length == 6 ? 'FF$s' : s, radix: 16);
    return parsed == null ? fallback : Color(parsed);
  }

  /// Built-in defaults matching mockup/final-design (navy + gold + green).
  static const fallback = BrandTheme(
    navy: Color(0xFF14305C),
    navyLight: Color(0xFF1F4C8A),
    gold: Color(0xFFFFC233),
    goldDark: Color(0xFFE08A00),
    orange: Color(0xFFF7931E),
    green: Color(0xFF4CB944),
    greenDark: Color(0xFF2E8B2A),
    blue: Color(0xFF2F80ED),
    blueDark: Color(0xFF1C5BB8),
    red: Color(0xFFE53935),
    cream: Color(0xFFFFF8E7),
    parchment: Color(0xFFFFEFC7),
    skyTop: Color(0xFF6EC6F5),
    skyBottom: Color(0xFFBFE8FF),
    textDark: Color(0xFF1B2A41),
    mascotEmoji: '🧒',
    avatars: {},
  );

  factory BrandTheme.fromJsonString(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final c = (json['colors'] as Map<String, dynamic>?) ?? const {};
    final f = fallback;
    final avatars = <String, BrandAvatar>{};
    for (final a in (json['avatars'] as List<dynamic>? ?? const [])) {
      final m = a as Map<String, dynamic>;
      final id = m['id'] as String;
      avatars[id] = BrandAvatar(
        id: id,
        name: m['name'] as String? ?? id,
        emoji: m['emoji'] as String? ?? '🙂',
        color: _hex(m['color'], f.gold),
      );
    }
    return BrandTheme(
      navy: _hex(c['navy'], f.navy),
      navyLight: _hex(c['navyLight'], f.navyLight),
      gold: _hex(c['gold'], f.gold),
      goldDark: _hex(c['goldDark'], f.goldDark),
      orange: _hex(c['orange'], f.orange),
      green: _hex(c['green'], f.green),
      greenDark: _hex(c['greenDark'], f.greenDark),
      blue: _hex(c['blue'], f.blue),
      blueDark: _hex(c['blueDark'], f.blueDark),
      red: _hex(c['red'], f.red),
      cream: _hex(c['cream'], f.cream),
      parchment: _hex(c['parchment'], f.parchment),
      skyTop: _hex(c['skyTop'], f.skyTop),
      skyBottom: _hex(c['skyBottom'], f.skyBottom),
      textDark: _hex(c['textDark'], f.textDark),
      mascotEmoji: json['mascotEmoji'] as String? ?? f.mascotEmoji,
      avatars: avatars,
      icons: {
        for (final e
            in ((json['icons'] as Map<String, dynamic>?) ?? const {}).entries)
          if (e.value is String && !e.key.startsWith('_'))
            e.key: e.value as String,
      },
    );
  }
}

class BrandAvatar {
  const BrandAvatar({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });
  final String id;
  final String name;
  final String emoji;
  final Color color;
}
