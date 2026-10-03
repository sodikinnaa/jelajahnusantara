import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight preferences (SharedPreferences). Progress lives in SQLite.
class AppSettings {
  const AppSettings({
    required this.soundFx,
    required this.music,
    required this.haptics,
  });
  final bool soundFx;
  final bool music;
  final bool haptics;

  AppSettings copyWith({bool? soundFx, bool? music, bool? haptics}) =>
      AppSettings(
        soundFx: soundFx ?? this.soundFx,
        music: music ?? this.music,
        haptics: haptics ?? this.haptics,
      );

  static const defaults = AppSettings(
    soundFx: true,
    music: true,
    haptics: true,
  );
}

abstract interface class SettingsStore {
  AppSettings load();
  Future<void> save(AppSettings settings);

  /// Mirror flag only; the DB player row is the onboarding source of truth.
  Future<void> setOnboardingCompleted(bool value);
  bool get onboardingCompleted;
}

class SharedPrefsSettingsStore implements SettingsStore {
  SharedPrefsSettingsStore(this._prefs);
  final SharedPreferences _prefs;

  static const kSoundFx = 'pref_sound_fx';
  static const kMusic = 'pref_bgm';
  static const kHaptics = 'pref_haptics';
  static const kOnboarding = 'onboarding_completed';

  @override
  AppSettings load() => AppSettings(
    soundFx: _prefs.getBool(kSoundFx) ?? AppSettings.defaults.soundFx,
    music: _prefs.getBool(kMusic) ?? AppSettings.defaults.music,
    haptics: _prefs.getBool(kHaptics) ?? AppSettings.defaults.haptics,
  );

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(kSoundFx, settings.soundFx);
    await _prefs.setBool(kMusic, settings.music);
    await _prefs.setBool(kHaptics, settings.haptics);
  }

  @override
  bool get onboardingCompleted => _prefs.getBool(kOnboarding) ?? false;

  @override
  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(kOnboarding, value);
}

class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([AppSettings? initial])
    : _settings = initial ?? AppSettings.defaults;
  AppSettings _settings;
  bool _onboarding = false;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> save(AppSettings settings) async => _settings = settings;

  @override
  bool get onboardingCompleted => _onboarding;

  @override
  Future<void> setOnboardingCompleted(bool value) async => _onboarding = value;
}
