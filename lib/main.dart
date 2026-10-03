import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/bootstrap/app_bootstrap.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootstrapGate());
}

/// Runs [GameBootstrap] and shows either the app or a fatal error screen
/// (corrupt content pack, DB open failure) instead of a white crash.
class BootstrapGate extends StatefulWidget {
  const BootstrapGate({super.key, this.bootstrap = GameBootstrap.run});

  final Future<BootstrapResult> Function() bootstrap;

  @override
  State<BootstrapGate> createState() => _BootstrapGateState();
}

class _BootstrapGateState extends State<BootstrapGate> {
  late Future<BootstrapResult> _future = widget.bootstrap();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<BootstrapResult>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          debugPrint('[bootstrap] FAILED: ${snap.error}');
          return FatalBootstrapErrorView(
            error: snap.error!,
            onRetry: () => setState(() => _future = widget.bootstrap()),
          );
        }
        final result = snap.data;
        if (result == null) return const BootstrapLoadingView();
        return ProviderScope(
          overrides: result.overrides,
          child: const EduQuestApp(),
        );
      },
    );
  }
}

/// Visible loading screen with the current bootstrap stage (never blank).
class BootstrapLoadingView extends StatelessWidget {
  const BootstrapLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF14305C),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Jelajah Nusantara',
                style: TextStyle(
                  color: Color(0xFFFFC233),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 16),
              ValueListenableBuilder<String>(
                valueListenable: GameBootstrap.stage,
                builder: (context, stage, _) => Text(
                  '$stage…',
                  key: const ValueKey('bootstrap-stage'),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FatalBootstrapErrorView extends StatelessWidget {
  const FatalBootstrapErrorView({
    super.key,
    required this.error,
    required this.onRetry,
  });
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF14305C),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 56),
                const SizedBox(height: 16),
                const Text(
                  'Aplikasi gagal dimuat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      '$error',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
