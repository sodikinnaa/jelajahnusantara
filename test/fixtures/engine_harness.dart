// Builds a real DefaultEduQuestEngine over a real Drift DB for tests.
import 'dart:io';

import 'package:eduquest/data/content/content_pack_loader.dart';
import 'package:eduquest/data/db/app_database.dart';
import 'package:eduquest/data/repositories/drift_game_store.dart';
import 'package:eduquest/domain/engine/default_engine.dart';
import 'package:eduquest/domain/engine/engine_api.dart';
import 'package:eduquest/domain/ids/id_generator.dart';
import 'package:eduquest/domain/models/content.dart';
import 'package:eduquest/domain/ports/game_store.dart';
import 'package:eduquest/domain/time/clock.dart';

import 'fixture_pack.dart';
import 'test_database.dart';

class EngineHarness {
  EngineHarness._(this.content, this.clock, this.file, this.ids);

  final LoadedContent content;
  final FakeClock clock;
  final File? file;
  final SequentialIdGenerator ids;
  late AppDatabase db;
  late DriftGameStore store;
  late DefaultEduQuestEngine engine;

  static Future<EngineHarness> create({
    FixturePack? pack,
    DateTime? now,
    bool fileBacked = false,
    void Function(String op)? fault,
  }) async {
    final content = await (pack ?? FixturePack.miniHistory()).load();
    File? file;
    if (fileBacked) {
      final dir = createTempDbDir();
      file = File('${dir.path}/game.sqlite');
    }
    final h = EngineHarness._(
      content,
      FakeClock(now ?? DateTime(2026, 10, 2, 10)),
      file,
      SequentialIdGenerator(prefix: 'sid'),
    );
    h._open(fault: fault);
    return h;
  }

  void _open({void Function(String op)? fault, LoadedContent? withContent}) {
    db = file == null ? openMemoryDb() : openFileDb(file!);
    store = DriftGameStore(db, debugFaultHook: fault);
    engine = engineFor(withContent ?? content, store);
  }

  DefaultEduQuestEngine engineFor(LoadedContent c, GameStore s) =>
      DefaultEduQuestEngine(
        config: c.config,
        content: c.pack,
        store: s,
        clock: clock,
        ids: ids,
      );

  /// Simulates an app restart (file-backed harness only).
  Future<void> restart({LoadedContent? withContent}) async {
    await db.close();
    _open(withContent: withContent);
  }

  Future<void> dispose() async {
    await db.close();
    final f = file;
    if (f != null && f.parent.existsSync()) {
      f.parent.deleteSync(recursive: true);
    }
  }

  Future<List<LedgerEntry>> ledger() =>
      store.transaction((tx) => tx.allLedger());

  Future<PlayerRecord?> player() => store.transaction((tx) => tx.getPlayer());

  Future<void> onboard() => engine.completeOnboarding(
    nickname: 'Budi',
    avatarId: content.config.policy.onboarding.avatarIds.first,
  );

  Future<QuizSessionView> startLevel(String levelId) async {
    final r = await engine.startLevelQuiz(levelId);
    if (r is! QuizStarted) throw StateError('not started: $r');
    return r.session;
  }

  static String wrongOption(ChoiceQuestion q) =>
      q.options.firstWhere((o) => o.id != q.correctOptionId).id;

  /// Answers the first [correct] questions correctly, the rest wrong.
  Future<List<AnswerFeedback>> answer(
    QuizSessionView s, {
    required int correct,
  }) async {
    final out = <AnswerFeedback>[];
    for (final (i, q) in s.questions.indexed) {
      out.add(
        await engine.submitAnswer(
          sessionId: s.sessionId,
          questionId: q.id,
          optionId: i < correct ? q.correctOptionId : wrongOption(q),
        ),
      );
      if (out.last.outOfLives) break;
    }
    return out;
  }

  Future<SessionResult> playLevel(
    String levelId, {
    required int correct,
  }) async {
    final s = await startLevel(levelId);
    await answer(s, correct: correct);
    return engine.completeSession(s.sessionId);
  }
}
