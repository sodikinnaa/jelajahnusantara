import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/settings/settings_store.dart';
import '../../core/theme/brand_theme.dart';
import '../../domain/engine/engine_api.dart';

/// Root dependencies. Always overridden in main.dart (AppBootstrap) and in
/// tests via ProviderScope(overrides: [...]).
final engineProvider = Provider<EduQuestEngine>(
  (ref) => throw UnimplementedError('engineProvider must be overridden'),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('settingsStoreProvider must be overridden'),
);

final audioServiceProvider = Provider<AudioService>(
  (ref) => SilentAudioService(),
);

final brandThemeProvider = Provider<BrandTheme>((ref) => BrandTheme.fallback);
