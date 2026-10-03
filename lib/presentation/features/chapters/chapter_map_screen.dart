import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/engine/engine_api.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/game_button.dart';
import '../../widgets/level_pin.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/chapters_controller.dart';

/// "Peta Petualangan": numbered pins on a winding path over sea + islands.
class ChapterMapScreen extends ConsumerWidget {
  const ChapterMapScreen({super.key, required this.chapterId});
  final String chapterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(chapterMapControllerProvider(chapterId));
    final title = value.value == null
        ? 'Chapter'
        : 'Chapter ${value.value!.chapter.order}';
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: title,
        onBack: () => goBackOr(context, '/chapters'),
      ),
      body: AsyncBody<ChapterView>(
        value: value,
        onRetry: () => ref.invalidate(chapterMapControllerProvider(chapterId)),
        onHome: () => context.go('/home'),
        data: (view) => _MapBody(view: view),
      ),
    );
  }
}

class _MapBody extends StatelessWidget {
  const _MapBody({required this.view});
  final ChapterView view;

  static const _rowHeight = 128.0;
  static const _slotWidth = 116.0;
  static const _pattern = [0.0, 0.6, 0.0, -0.6];

  void _onPinTap(BuildContext context, LevelNode node) {
    if (node.status == LevelStatus.locked) {
      final req = node.requiredLevelTitle;
      showGameSnack(
        context,
        req == null
            ? 'Selesaikan level sebelumnya untuk membuka level ini!'
            : 'Selesaikan $req untuk membuka level ini!',
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _LevelPreviewSheet(
        chapterOrder: view.chapter.order,
        node: node,
        onStart: () {
          Navigator.of(sheetContext).pop();
          context.push('/lesson/${node.level.id}');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4FC3E8), Color(0xFF1E88C8)],
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                children: [
                  Text(
                    'Peta Petualangan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: b.gold,
                      shadows: [
                        Shadow(color: b.navy, offset: const Offset(2, 2)),
                        Shadow(color: b.navy, offset: const Offset(-1, -1)),
                      ],
                    ),
                  ),
                  Text(
                    view.chapter.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 3)],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GameProgressBar(
                          value: view.progress,
                          height: 14,
                          label:
                              '${view.completedCount}/${view.levels.length} level',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final centers = <Offset>[];
                for (var i = 0; i < view.levels.length; i++) {
                  final a = _pattern[i % _pattern.length];
                  final x = (a + 1) / 2 * (w - _slotWidth) + _slotWidth / 2;
                  centers.add(Offset(x, i * _rowHeight + 46));
                }
                return SizedBox(
                  height: view.levels.length * _rowHeight + 16,
                  child: CustomPaint(
                    painter: _PathPainter(centers),
                    child: Stack(
                      children: [
                        for (var i = 0; i < view.levels.length; i++)
                          Positioned(
                            left: centers[i].dx - _slotWidth / 2,
                            top: i * _rowHeight + 8,
                            width: _slotWidth,
                            child: _PinSlot(
                              node: view.levels[i],
                              onTap: () => _onPinTap(context, view.levels[i]),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PinSlot extends StatelessWidget {
  const _PinSlot({required this.node, required this.onTap});
  final LevelNode node;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final id = node.level.id;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LevelPin(
          key: ValueKey('pin-$id'),
          number: node.level.order,
          status: node.status,
          stars: node.stars,
          blocked: node.block != null,
          blockKey: ValueKey('pin-block-$id'),
          size: 56,
          onTap: onTap,
        ),
        Text(
          node.level.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 12,
            height: 1.1,
            shadows: [
              Shadow(color: Colors.black, blurRadius: 3),
              Shadow(color: Colors.black54, offset: Offset(1, 1)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Islands under each pin + a dashed trail connecting them.
class _PathPainter extends CustomPainter {
  _PathPainter(this.centers);
  final List<Offset> centers;

  @override
  void paint(Canvas canvas, Size size) {
    final island = Paint()..color = const Color(0xFF7CC65A);
    final sand = Paint()..color = const Color(0xFFF3DB9A);
    for (final c in centers) {
      final r = Rect.fromCenter(
        center: c.translate(0, 34),
        width: 120,
        height: 70,
      );
      canvas.drawOval(r.inflate(6), sand);
      canvas.drawOval(r, island);
    }
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i + 1 < centers.length; i++) {
      final a = centers[i].translate(0, 40);
      final c = centers[i + 1].translate(0, -10);
      final ctrl = Offset((a.dx + c.dx) / 2 + (i.isEven ? 40 : -40), a.dy + 30);
      const steps = 22;
      for (var s = 0; s < steps; s += 2) {
        canvas.drawLine(
          _q(a, ctrl, c, s / steps),
          _q(a, ctrl, c, (s + 1) / steps),
          dash,
        );
      }
    }
  }

  Offset _q(Offset a, Offset b, Offset c, double t) {
    final u = 1 - t;
    return a * (u * u) + b * (2 * u * t) + c * (t * t);
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.centers != centers;
}

class _LevelPreviewSheet extends StatelessWidget {
  const _LevelPreviewSheet({
    required this.chapterOrder,
    required this.node,
    required this.onStart,
  });
  final int chapterOrder;
  final LevelNode node;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: InfoChip(
                label: 'Level $chapterOrder.${node.level.order}',
                icon: Icons.flag_rounded,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              node.level.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: b.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(node.level.description, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Center(child: StarRow(filled: node.stars, size: 26)),
            if (node.block != null) ...[
              const SizedBox(height: 12),
              CardPanel(
                color: const Color(0xFFFFE9E7),
                borderColor: b.red,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: b.red),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Kuis level ini membutuhkan pembaruan aplikasi. '
                        'Materi tetap bisa dibaca.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            GameButton(label: 'Mulai', large: true, onPressed: onStart),
          ],
        ),
      ),
    );
  }
}
