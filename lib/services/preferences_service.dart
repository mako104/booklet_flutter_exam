import 'package:shared_preferences/shared_preferences.dart';

/// Локальные настройки (SharedPreferences): язык, тема, сортировка библиотеки, первый запуск.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _kLanguage = 'language';
  static const _kDark = 'dark_theme';
  static const _kSort = 'library_sort';
  static const _kFirstLaunch = 'first_launch';

  String get languageCode => _prefs.getString(_kLanguage) ?? 'ru';
  Future<void> setLanguageCode(String code) => _prefs.setString(_kLanguage, code);

  bool get isDark => _prefs.getBool(_kDark) ?? false;
  Future<void> setDark(bool value) => _prefs.setBool(_kDark, value);

  String get librarySort => _prefs.getString(_kSort) ?? 'recent';
  Future<void> setLibrarySort(String value) => _prefs.setString(_kSort, value);

  bool get isFirstLaunch => _prefs.getBool(_kFirstLaunch) ?? true;
  Future<void> markLaunched() => _prefs.setBool(_kFirstLaunch, false);
}
