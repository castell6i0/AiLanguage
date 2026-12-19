import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/core_providers.dart';
import '../data/settings_store.dart';

@immutable
class AppSettings {
  const AppSettings({required this.themeMode, this.locale, this.motion = true, this.voice = UniVoice.male});

  final ThemeMode themeMode;
  final Locale? locale;
  final bool motion;
  final UniVoice voice;

  AppSettings copyWith({ThemeMode? themeMode, Locale? locale, bool? motion, UniVoice? voice}) => AppSettings(
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
        motion: motion ?? this.motion,
        voice: voice ?? this.voice,
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && other.themeMode == themeMode && other.locale == locale && other.motion == motion && other.voice == voice;

  @override
  int get hashCode => Object.hash(themeMode, locale, motion, voice);
}

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(sharedPreferencesProvider)),
);

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  AppSettings build() {
    final store = ref.watch(settingsStoreProvider);
    return AppSettings(
      themeMode: store.readThemeMode(),
      locale: store.readLocale(),
      motion: store.readMotion(),
      voice: store.readVoice(),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _store.writeThemeMode(mode);
  }

  Future<void> toggleBrightness(Brightness current) =>
      setThemeMode(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);

  Future<void> setMotion(bool enabled) async {
    state = state.copyWith(motion: enabled);
    await _store.writeMotion(enabled);
  }

  Future<void> setVoice(UniVoice voice) async {
    state = state.copyWith(voice: voice);
    await _store.writeVoice(voice);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _store.writeLocale(locale);
  }
}
