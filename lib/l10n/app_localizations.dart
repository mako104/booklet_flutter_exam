import 'package:flutter/material.dart';

import 'strings_en.dart';
import 'strings_kk.dart';
import 'strings_ru.dart';

/// Локализация приложения: казахский, русский и английский языки.
/// Язык меняется без перезапуска (SettingsCubit -> MaterialApp.locale).
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('kk'), Locale('ru'), Locale('en')];

  static const Map<String, Map<String, String>> _all = {
    'en': stringsEn,
    'ru': stringsRu,
    'kk': stringsKk,
  };

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ?? AppLocalizations(const Locale('en'));

  /// Перевод по ключу. `{name}` в строке заменяется значением из [args].
  String tr(String key, [Map<String, String>? args]) {
    var text = _all[locale.languageCode]?[key] ?? stringsEn[key] ?? key;
    if (args != null) {
      args.forEach((k, v) => text = text.replaceAll('{$k}', v));
    }
    return text;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => _isSupported(locale.languageCode);

  bool _isSupported(String code) => code == 'en' || code == 'ru' || code == 'kk';

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}

extension LocalizationContext on BuildContext {
  String tr(String key, {Map<String, String>? args}) => AppLocalizations.of(this).tr(key, args);
}
