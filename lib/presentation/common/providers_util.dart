import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Screens show [ErrorView] with an explicit retry instead of Riverpod's
/// automatic exponential retry (keeps tests deterministic, no hidden timers).
Duration? noRetry(int retryCount, Object error) => null;

/// Pops when possible, otherwise navigates to [fallback].
void goBackOr(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
