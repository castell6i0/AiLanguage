import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'settings.themeMode';
  static const _localeKey = 'settings.locale';
  static const _motionKey = 'settings.motion';

  ThemeMode readThemeMode() {
    final name = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere((m) => m.name == name, orElse: () => ThemeMode.system);
  }

  Future<void> writeThemeMode(ThemeMode mode) => _prefs.setString(_themeKey, mode.name);

  bool readMotion() => _prefs.getBool(_motionKey) ?? true;

  Future<void> writeMotion(bool enabled) => _prefs.setBool(_motionKey, enabled);

  Locale? readLocale() {
    final code = _prefs.getString(_localeKey);
    return code == null ? null : Locale(code);
  }

  Future<void> writeLocale(Locale? locale) => locale == null
      ? _prefs.remove(_localeKey)
      : _prefs.setString(_localeKey, locale.languageCode);
}
