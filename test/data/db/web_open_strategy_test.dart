// Policy guarding against drift 2.31.0's unbounded worker probe (web hang).
import 'dart:async';

import 'package:eduquest/data/db/connection/web_open_strategy.dart';
import 'package:flutter_test/flutter_test.dart';

const _fast = WebOpenTimeouts(
  probe: Duration(milliseconds: 50),
  open: Duration(milliseconds: 100),
);

Future<T> _never<T>() => Completer<T>().future;

void main() {
  final logs = <String>[];
  setUp(logs.clear);

  test(
    'hung worker probe falls back to main-thread DB (no endless wait)',
    () async {
      var openedProbed = false;
      final r = await openWithFallback<String, String>(
        probe: _never,
        openProbed: (_) async {
          openedProbed = true;
          return 'worker';
        },
        fallback: () async => 'main-thread',
        log: logs.add,
        timeouts: _fast,
      );
      expect(r, 'main-thread');
      expect(openedProbed, isFalse);
      expect(logs.any((l) => l.contains('fallback')), isTrue);
    },
  );

  test('failing worker probe also falls back', () async {
    final r = await openWithFallback<String, String>(
      probe: () async => throw StateError('Worker emitted an error'),
      openProbed: (_) async => 'worker',
      fallback: () async => 'main-thread',
      log: logs.add,
      timeouts: _fast,
    );
    expect(r, 'main-thread');
  });

  test('successful probe opens through the worker, no fallback', () async {
    var fellBack = false;
    final r = await openWithFallback<String, String>(
      probe: () async => 'probed',
      openProbed: (p) async => 'worker:$p',
      fallback: () async {
        fellBack = true;
        return 'main-thread';
      },
      log: logs.add,
      timeouts: _fast,
    );
    expect(r, 'worker:probed');
    expect(fellBack, isFalse);
  });

  test('hang AFTER probe surfaces an error and never opens a second '
      'writer', () async {
    var fellBack = false;
    await expectLater(
      openWithFallback<String, String>(
        probe: () async => 'probed',
        openProbed: (_) => _never(),
        fallback: () async {
          fellBack = true;
          return 'main-thread';
        },
        log: logs.add,
        timeouts: _fast,
      ),
      throwsA(
        isA<WebDatabaseOpenException>().having(
          (e) => e.stage,
          'stage',
          contains('worker'),
        ),
      ),
    );
    expect(fellBack, isFalse);
  });

  test('hung fallback surfaces an error too', () async {
    await expectLater(
      openWithFallback<String, String>(
        probe: _never,
        openProbed: (_) async => 'worker',
        fallback: _never,
        log: logs.add,
        timeouts: _fast,
      ),
      throwsA(isA<WebDatabaseOpenException>()),
    );
  });
}
