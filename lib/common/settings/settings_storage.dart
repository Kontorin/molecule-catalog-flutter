import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  SettingsStorage._(this._preferences);

  final SharedPreferencesWithCache _preferences;

  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale';
  static const _keys = {_themeModeKey, _localeKey};

  static Future<SettingsStorage> create() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: _keys),
    );
    return SettingsStorage._(preferences);
  }

  ThemeMode get themeMode => switch (_readString(_themeModeKey)) {
    'dark' => ThemeMode.dark,
    _ => ThemeMode.light,
  };

  Locale get locale => switch (_readString(_localeKey)) {
    'en' => const Locale('en'),
    _ => const Locale('ru'),
  };

  Future<void> setThemeMode(ThemeMode mode) =>
      _preferences.setString(_themeModeKey, mode.name);

  Future<void> setLocale(Locale locale) =>
      _preferences.setString(_localeKey, locale.languageCode);

  String? _readString(String key) {
    try {
      return _preferences.getString(key);
    } on TypeError {
      return null;
    }
  }
}
