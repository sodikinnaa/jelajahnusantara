import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/engine/engine_api.dart';
import '../common/format.dart';
import '../features/lives/controllers/lives_controller.dart';
import '../theme/app_theme.dart';
import 'decor.dart';
import 'game_button.dart';
import 'stat_widgets.dart';

enum OutOfLivesOutcome { refilled, dismissed }

/// Reusable "Nyawa Kamu Habis!" dialog. V1: NO ad option, only optional
/// coin refill (when policy allows) and "Kembali".
Future<OutOfLivesOutcome> showOutOfLivesDialog(
  BuildContext context,
  LivesView lives,
) async {
  final result = await showDialog<OutOfLivesOutcome>(
    context: context,
    barrierDismissible: false,
    builder: (_) => OutOfLivesDialog(lives: lives),
  );
  return result ?? OutOfLivesOutcome.dismissed;
}

class OutOfLivesDialog extends ConsumerStatefulWidget {
  const OutOfLivesDialog({super.key, required this.lives});
  final LivesView lives;

  @override
  ConsumerState<OutOfLivesDialog> createState() => _OutOfLivesDialogState();
}

class _OutOfLivesDialogState extends ConsumerState<OutOfLivesDialog> {
  String? _message;

  Future<void> _refill() async {
    RefillResult? result;
    try {
      result = await ref.read(livesControllerProvider.notifier).refill();
    } catch (_) {
      if (mounted) setState(() => _message = 'Gagal mengisi nyawa. Coba lagi.');
      return;
    }
    if (!mounted || result == null) return;
    switch (result) {
      case RefillSucceeded():
        Navigator.of(context).pop(OutOfLivesOutcome.refilled);
      case RefillInsufficientCoins():
        setState(() => _message = 'Koin tidak cukup');
      case RefillNotAvailable():
        setState(() => _message = 'Isi ulang nyawa tidak tersedia.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final lives = widget.lives;
    final busy = ref.watch(livesControllerProvider);
    final cost = lives.refillCostCoins;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.heart_broken_rounded, size: 72, color: b.red),
            const SizedBox(height: 8),
            Text(
              'Nyawa Kamu Habis!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: b.navy,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const HeartIcon(size: 20),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'Nyawa: ${lives.current}/${lives.max}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (lives.secondsToNextLife != null) ...[
              const SizedBox(height: 6),
              CountdownText(
                seconds: lives.secondsToNextLife!,
                builder: (context, left) => Text(
                  'Nyawa berikutnya dalam ${formatCountdown(left, compact: true)}',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (lives.clockRollbackDetected) ...[
              const SizedBox(height: 6),
              const Text(
                'Waktu perangkat berubah. Pemulihan nyawa dijeda sementara.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 6),
            const Text(
              'Kamu tetap bisa membaca materi pelajaran.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (cost != null) ...[
              GameButton(
                label: 'Gunakan $cost Koin',
                leading: const CoinIcon(size: 22),
                busy: busy,
                onPressed: lives.canAffordRefill && !busy ? _refill : null,
              ),
              if (!lives.canAffordRefill || _message != null) ...[
                const SizedBox(height: 6),
                Text(
                  _message ?? 'Koin tidak cukup',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: b.red, fontWeight: FontWeight.w700),
                ),
              ],
              const SizedBox(height: 12),
            ] else if (_message != null) ...[
              Text(_message!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
            GameButton(
              label: 'Kembali',
              variant: GameButtonVariant.blue,
              onPressed: busy
                  ? null
                  : () =>
                        Navigator.of(context).pop(OutOfLivesOutcome.dismissed),
            ),
          ],
        ),
      ),
    );
  }
}
