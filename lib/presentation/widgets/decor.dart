import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/brand_theme.dart';
import '../theme/app_theme.dart';

/// Circular avatar badge using the brand placeholder glyph + colour.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.avatar,
    this.size = 56,
    this.selected = false,
  });
  final BrandAvatar avatar;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color.lerp(avatar.color, Colors.white, 0.45)!, avatar.color],
        ),
        border: Border.all(
          color: selected ? b.green : b.gold,
          width: selected ? 4 : 3,
        ),
        boxShadow: [
          BoxShadow(
            color: selected ? b.green.withValues(alpha: 0.6) : Colors.black26,
            blurRadius: selected ? 10 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        avatar.emoji,
        style: TextStyle(fontSize: size * 0.5, height: 1),
      ),
    );
  }
}

/// Sky-to-grass adventure backdrop recreated with gradients and emoji
/// glyphs (no licensed raster illustrations in V1).
class AdventureBackdrop extends StatelessWidget {
  const AdventureBackdrop({
    super.key,
    required this.child,
    this.showScenery = true,
  });
  final Widget child;
  final bool showScenery;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [b.skyTop, b.skyBottom, const Color(0xFFBFE6A8), b.green],
          stops: const [0, 0.5, 0.78, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showScenery) ...[
            const Positioned(left: 12, top: 90, child: _Glyph('☁️', 40, 0.8)),
            const Positioned(right: 20, top: 140, child: _Glyph('☁️', 30, 0.7)),
            const Positioned(
              left: -10,
              bottom: 40,
              child: _Glyph('🌴', 70, 0.55),
            ),
            const Positioned(
              right: -6,
              bottom: 70,
              child: _Glyph('⛰️', 80, 0.45),
            ),
            const Positioned(
              right: 60,
              bottom: 20,
              child: _Glyph('🛕', 54, 0.4),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph(this.glyph, this.size, this.opacity);
  final String glyph;
  final double size;
  final double opacity;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      opacity: opacity,
      child: Text(glyph, style: TextStyle(fontSize: size, height: 1)),
    ),
  );
}

/// Lesson / question picture with a fallback illustration when the asset
/// path is null or fails to load (the fallback is also shown while loading).
class LessonIllustration extends StatelessWidget {
  const LessonIllustration({
    super.key,
    required this.imagePath,
    this.height = 170,
    this.icon = Icons.account_balance_rounded,
  });
  final String? imagePath;
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fallback = _Fallback(height: height, icon: icon);
    final path = imagePath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: path == null || path.isEmpty
            ? fallback
            : Image.asset(
                path,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync ? fallback : child,
                errorBuilder: (context, error, stack) => fallback,
              ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.height, required this.icon});
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Container(
      key: const ValueKey('lesson-fallback-image'),
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [b.orange, b.gold, const Color(0xFF9BD07A), b.greenDark],
          stops: const [0, 0.4, 0.75, 1],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: height * 0.1,
            right: 24,
            child: Container(
              width: height * 0.22,
              height: height * 0.22,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF3B0),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Icon(icon, size: height * 0.5, color: b.navy.withValues(alpha: 0.75)),
        ],
      ),
    );
  }
}

/// Ticking text for a server-provided countdown. Pure display: decrements
/// the given seconds locally; calls [onFinished] at zero.
class CountdownText extends StatefulWidget {
  const CountdownText({
    super.key,
    required this.seconds,
    required this.builder,
    this.onFinished,
  });
  final int seconds;
  final Widget Function(BuildContext context, int secondsLeft) builder;
  final VoidCallback? onFinished;

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    if (_left <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left -= 1);
      if (_left <= 0) {
        t.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void didUpdateWidget(covariant CountdownText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds) {
      _left = widget.seconds;
      _start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
