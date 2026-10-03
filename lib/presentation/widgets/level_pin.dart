import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/engine/engine_api.dart';
import '../theme/app_theme.dart';
import 'stat_widgets.dart';

/// Numbered map pin: gold/orange + stars (completed), glowing green
/// (current/unlocked), grey + padlock (locked). Optional warning badge for
/// content-blocked levels.
class LevelPin extends StatelessWidget {
  const LevelPin({
    super.key,
    required this.number,
    required this.status,
    required this.stars,
    this.blocked = false,
    this.blockKey,
    this.size = 60,
    this.onTap,
  });

  final int number;
  final LevelStatus status;
  final int stars;
  final bool blocked;
  final Key? blockKey;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final (Color fill, Color dark) = switch (status) {
      LevelStatus.completed => (b.orange, b.goldDark),
      LevelStatus.unlocked => (b.green, b.greenDark),
      LevelStatus.locked => (const Color(0xFF9AA3AE), const Color(0xFF5F6873)),
    };
    final pin = SizedBox(
      width: size,
      height: size * 1.15,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Teardrop: rotated rounded square with a sharp bottom corner.
          Positioned(
            top: size * 0.08,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: size * 0.78,
                height: size * 0.78,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color.lerp(fill, Colors.white, 0.35)!, fill, dark],
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(size),
                    topRight: Radius.circular(size),
                    bottomLeft: Radius.circular(size),
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: status == LevelStatus.unlocked
                          ? b.green.withValues(alpha: 0.7)
                          : Colors.black26,
                      blurRadius: status == LevelStatus.unlocked ? 14 : 4,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: size * 0.2,
            child: SizedBox(
              width: size * 0.6,
              height: size * 0.5,
              child: FittedBox(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 3)],
                  ),
                ),
              ),
            ),
          ),
          if (blocked)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                key: blockKey,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: b.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.priority_high_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          pin,
          SizedBox(
            height: 24,
            child: switch (status) {
              LevelStatus.locked => Icon(
                Icons.lock_rounded,
                color: const Color(0xFF4A525C),
                size: 22,
              ),
              LevelStatus.completed => StarRow(filled: stars, size: 16),
              LevelStatus.unlocked => StarRow(
                filled: 0,
                size: 14,
                emptyColor: Colors.white70,
              ),
            },
          ),
        ],
      ),
    );
  }
}
