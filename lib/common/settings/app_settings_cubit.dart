import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_settings_state.dart';
import 'settings_storage.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit([SettingsStorage? storage])
    : _storage = storage,
      super(
        AppSettingsState(
          themeMode: storage?.themeMode ?? ThemeMode.light,
          locale: storage?.locale ?? const Locale('ru'),
        ),
      );

  final SettingsStorage? _storage;

  Future<bool> setDarkTheme(bool enabled) async {
    final mode = enabled ? ThemeMode.dark : ThemeMode.light;
    emit(state.copyWith(themeMode: mode));
    try {
      await _storage?.setThemeMode(mode);
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> setLanguage(String languageCode) async {
    if (languageCode != 'ru' && languageCode != 'en') {
      return false;
    }

    final locale = Locale(languageCode);
    emit(state.copyWith(locale: locale));
    try {
      await _storage?.setLocale(locale);
      return true;
    } on Object {
      return false;
    }
  }
}
