import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Generic icon slots resolved through the brand pack (`theme.json` -> icons).
/// Names describe UI roles only, never topic content.
abstract final class IconSlots {
  static const coin = 'hud.coin';
  static const lives = 'hud.lives';
  static const streak = 'hud.streak';
  static const trophy = 'hud.trophy';
  static const tileChapter = 'tile.chapter';
  static const tileProfile = 'tile.profile';
  static const continueAdventure = 'action.continue_adventure';
  static const settingsMusic = 'settings.music';
  static const settingsSound = 'settings.sound';
  static const settingsVibrate = 'settings.vibrate';
  static const settingsAbout = 'settings.about';
  static const settingsLicense = 'settings.license';
}

/// Brand-pack raster icon with a built-in Material [fallback] when the slot is
/// not configured or the asset fails to load. Always [size] x [size].
class BrandIcon extends StatelessWidget {
  const BrandIcon(
    this.slot, {
    super.key,
    required this.fallback,
    this.size = 24,
    this.fallbackColor,
    this.semanticLabel,
  });

  final String slot;
  final IconData fallback;
  final double size;
  final Color? fallbackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fallbackIcon = Icon(
      fallback,
      size: size,
      color: fallbackColor,
      semanticLabel: semanticLabel,
    );
    final asset = context.brand.iconAsset(slot);
    if (asset == null) return fallbackIcon;
    return SizedBox.square(
      dimension: size,
      child: Image.asset(
        asset,
        key: ValueKey('brand-icon-$slot'),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => fallbackIcon,
      ),
    );
  }
}
