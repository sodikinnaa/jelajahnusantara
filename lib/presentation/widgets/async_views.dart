import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/engine/engine_api.dart';
import '../theme/app_theme.dart';
import 'game_button.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Memuat...'});
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: context.brand.navy),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// Friendly error panel; never exposes stack traces.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.error, this.onRetry, this.onHome});
  final Object? error;
  final VoidCallback? onRetry;
  final VoidCallback? onHome;

  static String describe(Object? error) {
    if (error is NicknameInvalid) return error.message;
    return 'Terjadi kesalahan saat memuat data. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: b.navyLight),
            const SizedBox(height: 12),
            Text(
              'Ups, ada masalah',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(describe(error), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            if (onRetry != null)
              GameButton(
                label: 'Coba Lagi',
                icon: Icons.refresh_rounded,
                variant: GameButtonVariant.blue,
                onPressed: onRetry,
              ),
            if (onHome != null) ...[
              const SizedBox(height: 12),
              GameButton(
                label: 'Beranda',
                icon: Icons.home_rounded,
                variant: GameButtonVariant.neutral,
                onPressed: onHome,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Renders an [AsyncValue] with shared loading / error views.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.onHome,
  });
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) => value.when(
    data: data,
    loading: () => const LoadingView(),
    error: (e, _) => ErrorView(error: e, onRetry: onRetry, onHome: onHome),
  );
}

/// Shows a floating snackbar, replacing any current one.
void showGameSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
