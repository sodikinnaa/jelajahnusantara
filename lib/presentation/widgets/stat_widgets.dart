import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'brand_icon.dart';

/// Coin glyph: the brand-pack `hud.coin` icon when configured, otherwise the
/// gold "K" vector recreation of the icon sheet coin.
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    if (b.iconAsset(IconSlots.coin) != null) {
      return BrandIcon(
        IconSlots.coin,
        fallback: Icons.monetization_on_rounded,
        fallbackColor: b.gold,
        size: size,
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color.lerp(b.gold, Colors.white, 0.4)!, b.gold, b.orange],
          stops: const [0, 0.55, 1],
          center: const Alignment(-0.3, -0.4),
        ),
        border: Border.all(color: b.goldDark, width: size * 0.08),
      ),
      child: Text(
        'K',
        style: TextStyle(
          color: b.goldDark,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.5,
          height: 1,
        ),
      ),
    );
  }
}

/// Rounded pill showing an icon + value (coin, hearts, streak).
class StatPill extends StatelessWidget {
  const StatPill({
    super.key,
    required this.icon,
    required this.value,
    this.dark = true,
  });
  final Widget icon;
  final String value;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
      decoration: BoxDecoration(
        color: dark ? b.navy.withValues(alpha: 0.85) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: dark ? Colors.white24 : b.navy.withValues(alpha: 0.12),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: dark ? Colors.white : b.textDark,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeartIcon extends StatelessWidget {
  const HeartIcon({super.key, this.size = 22});
  final double size;
  @override
  Widget build(BuildContext context) => BrandIcon(
    IconSlots.lives,
    fallback: Icons.favorite_rounded,
    fallbackColor: context.brand.red,
    size: size,
  );
}

class FlameIcon extends StatelessWidget {
  const FlameIcon({super.key, this.size = 22});
  final double size;
  @override
  Widget build(BuildContext context) => BrandIcon(
    IconSlots.streak,
    fallback: Icons.local_fire_department_rounded,
    fallbackColor: context.brand.orange,
    size: size,
  );
}

/// Rounded progress bar with an optional centered label.
class GameProgressBar extends StatelessWidget {
  const GameProgressBar({
    super.key,
    required this.value,
    this.label,
    this.height = 16,
    this.color,
    this.background,
  });
  final double value;
  final String? label;
  final double height;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final fill = color ?? b.green;
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: background ?? Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(height),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.lerp(fill, Colors.white, 0.35)!, fill],
                  ),
                ),
              ),
            ),
            if (label != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label!,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: height * 0.7,
                        height: 1,
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Player XP bar: "850/1200 XP".
class XpBar extends StatelessWidget {
  const XpBar({
    super.key,
    required this.fraction,
    required this.totalXp,
    required this.nextLevelXp,
    this.height = 18,
  });
  final double fraction;
  final int totalXp;
  final int nextLevelXp;
  final double height;

  @override
  Widget build(BuildContext context) => GameProgressBar(
    value: fraction,
    height: height,
    label: '$totalXp/$nextLevelXp XP',
  );
}

/// 3 stars, [filled] of them gold.
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.filled,
    this.size = 18,
    this.total = 3,
    this.emptyColor,
    this.raiseMiddle = false,
  });
  final int filled;
  final int total;
  final double size;
  final Color? emptyColor;
  final bool raiseMiddle;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(total, (i) {
        final on = i < filled;
        final big = raiseMiddle && i == 1;
        final s = big ? size * 1.25 : size;
        return Padding(
          padding: EdgeInsets.only(bottom: big ? size * 0.3 : 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.star_rounded,
                size: s + 4,
                color: on ? b.goldDark : Colors.black26,
              ),
              Icon(
                Icons.star_rounded,
                key: ValueKey(on ? 'star-filled' : 'star-empty'),
                size: s,
                color: on ? b.gold : (emptyColor ?? const Color(0xFFD6DCE5)),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Chunky rounded content card (white or cream/parchment).
class CardPanel extends StatelessWidget {
  const CardPanel({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.onTap,
  });
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? Colors.black.withValues(alpha: 0.06),
          width: borderColor == null ? 1 : 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F14305C),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small rounded chip, e.g. the "nilai demo sementara" label.
class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.textColor,
  });
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final fg = textColor ?? b.textDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? b.parchment,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
