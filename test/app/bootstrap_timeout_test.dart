// A database that never opens must end in a visible error, not a blank or
// endless loading screen.
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:eduquest/app/bootstrap/app_bootstrap.dart';
import 'package:eduquest/core/audio/audio_service.dart';
import 'package:eduquest/core/settings/settings_store.dart';
import 'package:eduquest/data/db/app_database.dart';
import 'package:eduquest/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase _neverOpeningDb(String _) =>
    AppDatabase(LazyDatabase(() => Completer<QueryExecutor>().future));

Future<BootstrapResult> _boot() => GameBootstrap.run(
  openDatabase: _neverOpeningDb,
  settings: InMemorySettingsStore(),
  audioFactory: (_) => SilentAudioService(),
  databaseTimeout: const Duration(milliseconds: 200),
);

void main() {
  testWidgets('hung DB open -> stage timeout error', (tester) async {
    final error = await tester.runAsync(() async {
      try {
        await _boot();
        return null;
      } catch (e) {
        return e;
      }
    });
    expect(error, isA<BootstrapStageTimeout>());
    expect(error.toString(), contains('Membuka database'));
  });

  testWidgets('BootstrapGate shows stage while loading, then error screen', (
    tester,
  ) async {
    final pending = Completer<BootstrapResult>();
    await tester.pumpWidget(BootstrapGate(bootstrap: () => pending.future));
    await tester.pump();
    expect(find.text('Jelajah Nusantara'), findsOneWidget);
    expect(find.byKey(const ValueKey('bootstrap-stage')), findsOneWidget);

    pending.completeError(
      const BootstrapStageTimeout('Membuka database', Duration(seconds: 45)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Aplikasi gagal dimuat'), findsOneWidget);
    expect(find.textContaining('Membuka database'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
