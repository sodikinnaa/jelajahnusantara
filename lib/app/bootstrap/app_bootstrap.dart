import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio/audio_service.dart';
import '../../core/settings/settings_store.dart';
import '../../core/theme/brand_theme.dart';
import '../../data/content/content_pack_loader.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/drift_game_store.dart';
import '../../domain/engine/default_engine.dart';
import '../../domain/engine/engine_api.dart';
import '../../domain/ids/id_generator.dart';
import '../../domain/time/clock.dart';
import '../di/providers.dart';
import 'asset_content_source.dart';

/// Engine version reported in Settings > Tentang Aplikasi.
const kEngineVersion = '1.0.0';

/// Which product to boot. Chosen at build time; no product conditionals in
/// engine code: `--dart-define=GAME_ID=<content pack id>`.
const kGameId = String.fromEnvironment('GAME_ID', defaultValue: 'history_id');

class BootstrapStageTimeout implements Exception {
  const BootstrapStageTimeout(this.stage, this.timeout);
  final String stage;
  final Duration timeout;

  @override
  String toString() =>
      'Tahap "$stage" tidak selesai dalam ${timeout.inSeconds} detik.';
}

class BootstrapResult {
  BootstrapResult({
    required this.engine,
    required this.settings,
    required this.audio,
    required this.brand,
    required this.database,
  });
  final EduQuestEngine engine;
  final SettingsStore settings;
  final AudioService audio;
  final BrandTheme brand;
  final AppDatabase database;

  List<Override> get overrides => [
    engineProvider.overrideWithValue(engine),
    settingsStoreProvider.overrideWithValue(settings),
    audioServiceProvider.overrideWithValue(audio),
    brandThemeProvider.overrideWithValue(brand),
  ];
}

/// GameBootstrap (konep.md §40): read flavor/game id -> load GameConfig &
/// content pack (validated) -> load brand pack -> open SQLite -> build engine.
/// V1: never initialises any ads SDK (none is a dependency).
///
/// Every awaited stage is named (shown on the loading screen and logged to the
/// console as `[bootstrap] ...`) and bounded by a timeout, so a stuck stage
/// surfaces as an error screen instead of an endless blank/loading screen.
class GameBootstrap {
  /// Current stage label, observed by the loading screen.
  static final ValueNotifier<String> stage = ValueNotifier('Memulai');

  static Future<T> _step<T>(
    String label,
    Duration timeout,
    Future<T> Function() action,
  ) async {
    stage.value = label;
    debugPrint('[bootstrap] $label');
    try {
      return await action().timeout(timeout);
    } on TimeoutException {
      throw BootstrapStageTimeout(label, timeout);
    }
  }

  static Future<BootstrapResult> run({
    String gameId = kGameId,
    AssetBundle? bundle,
    AppDatabase Function(String name)? openDatabase,
    Clock clock = const SystemClock(),
    IdGenerator? ids,
    SettingsStore? settings,
    AudioService Function(AppSettings settings)? audioFactory,
    bool? strictContent,
    Duration stageTimeout = const Duration(seconds: 15),
    // Web worker probe (8s) + open (20s) + fallback fit inside this.
    Duration databaseTimeout = const Duration(seconds: 45),
  }) async {
    final assets = bundle ?? rootBundle;
    final loaded = await _step(
      'Memuat konten',
      stageTimeout,
      () => ContentPackLoader(AssetContentSource(assets)).load(
        'assets/content/$gameId',
        strict: strictContent ?? kDebugMode,
        engineVersion: kEngineVersion,
      ),
    );
    final config = loaded.config;

    BrandTheme brand;
    try {
      brand = BrandTheme.fromJsonString(
        await assets.loadString(
          'assets/brands/${config.brandPackId}/theme.json',
          cache: false,
        ),
      );
    } catch (e) {
      debugPrint('Brand pack unavailable, using fallback theme: $e');
      brand = BrandTheme.fallback;
    }

    final store =
        settings ??
        SharedPrefsSettingsStore(
          await _step(
            'Memuat pengaturan',
            stageTimeout,
            SharedPreferences.getInstance,
          ),
        );
    final appSettings = store.load();

    // One database per game id so products never share progress.
    final db = (openDatabase ?? AppDatabase.openNamed)(
      'eduquest_${config.gameId}',
    );
    final engine = DefaultEduQuestEngine(
      config: config,
      content: loaded.pack,
      store: DriftGameStore(db),
      clock: clock,
      ids: ids ?? RandomIdGenerator(),
      engineVersion: kEngineVersion,
    );
    // Touch the DB now so open/migration failures surface on the splash.
    final hasPlayer = await _step(
      'Membuka database',
      databaseTimeout,
      engine.hasPlayer,
    );
    stage.value = 'Siap';
    debugPrint('[bootstrap] ready (hasPlayer=$hasPlayer)');
    if (store.onboardingCompleted != hasPlayer) {
      await store.setOnboardingCompleted(hasPlayer);
    }

    final audio =
        (audioFactory ??
        (s) => AudioPlayersAudioService(sfxEnabled: s.soundFx))(appSettings);
    return BootstrapResult(
      engine: engine,
      settings: store,
      audio: audio,
      brand: brand,
      database: db,
    );
  }
}
