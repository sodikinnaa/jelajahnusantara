import '../../core/theme/brand_theme.dart';

/// Display formatting only (no game math).

/// 1250 -> "1.250" (Indonesian thousands separator).
String formatNumber(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

/// Seconds -> "HH:MM:SS" (or "MM:SS" when under one hour and [compact]).
String formatCountdown(int seconds, {bool compact = false}) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  if (compact && h == 0) return '${two(m)}:${two(sec)}';
  return '${two(h)}:${two(m)}:${two(sec)}';
}

/// Avatar display info. Falls back to a generic glyph when the brand pack
/// does not define the id (no licensed avatar art in V1).
BrandAvatar avatarFor(BrandTheme brand, String id, {int index = 0}) {
  final known = brand.avatars[id];
  if (known != null) return known;
  const glyphs = ['🧭', '🗺️', '🦅', '🏝️', '⛵'];
  final raw = id.startsWith('avatar_') ? id.substring(7) : id;
  final name = raw.isEmpty
      ? BrandTheme.fallbackAvatar.name
      : raw[0].toUpperCase() + raw.substring(1).replaceAll('_', ' ');
  return BrandAvatar(
    id: id,
    name: name,
    emoji: glyphs[index % glyphs.length],
    color: BrandTheme.fallbackAvatar.color,
  );
}
